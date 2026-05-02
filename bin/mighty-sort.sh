#!/bin/bash

# ==========================================
# Mighty J. Pro Organizer (With Undo & CLI)
# ==========================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

TRASH_DIR="$HOME/.local/share/MightyJ/trash"
HISTORY_FILE="$HOME/.organizer_history.log"
mkdir -p "$TRASH_DIR"
FREED_SPACE=0

# Detect System Opener
if command -v xdg-open &> /dev/null; then OPENER="xdg-open";
elif command -v open &> /dev/null; then OPENER="open";
else OPENER=""; fi

# Function: Human Readable Size
get_size() {
    local file="$1"
    [ ! -e "$file" ] && echo "0 B" && return
    local bytes=$(stat -c %s "$file" 2>/dev/null || echo 0)
    if [ "$bytes" -lt 1024 ]; then echo "${bytes} B"
    elif [ "$bytes" -lt 1048576 ]; then echo "$(awk "BEGIN {printf \"%.2f\", $bytes/1024}") KB"
    elif [ "$bytes" -lt 1073741824 ]; then echo "$(awk "BEGIN {printf \"%.2f\", $bytes/1048576}") MB"
    else echo "$(awk "BEGIN {printf \"%.2f\", $bytes/1073741824}") GB"; fi
}

# Function: Raw Bytes to Human
get_size_from_bytes() {
    local bytes=$1
    if [ "$bytes" -lt 1024 ]; then echo "${bytes} B"
    elif [ "$bytes" -lt 1048576 ]; then echo "$(awk "BEGIN {printf \"%.2f\", $bytes/1024}") KB"
    elif [ "$bytes" -lt 1073741824 ]; then echo "$(awk "BEGIN {printf \"%.2f\", $bytes/1048576}") MB"
    else echo "$(awk "BEGIN {printf \"%.2f\", $bytes/1073741824}") GB"; fi
}

# Function: Log Action
log_action() {
    local action="$1"
    local source_path="$2"
    local target_path="$3"
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $action | $source_path | $target_path" >> "$HISTORY_FILE"
}

# Function: Undo Last Action
undo_last() {
    if [ ! -f "$HISTORY_FILE" ]; then echo -e "${RED}No history found.${NC}"; return; fi
    local last_line=$(tail -n 1 "$HISTORY_FILE")
    [ -z "$last_line" ] && echo -e "${RED}History is empty.${NC}" && return

    IFS=' | ' read -r date time action file target <<< "$last_line"
    
    echo -e "${YELLOW}Undoing: $action $file${NC}"
    
    case $action in
        MOVE)
            if [ -f "$target/$file" ]; then
                mv "$target/$file" "./$file" && echo -e "${GREEN}Moved back to current directory.${NC}"
            else
                echo -e "${RED}Error: Could not find file at $target/$file${NC}"
            fi
            ;;
        DELETE)
            local trash_file="$TRASH_DIR/$file"
            if [ -f "$trash_file" ]; then
                mv "$trash_file" "./$file" && echo -e "${GREEN}Restored from trash.${NC}"
            else
                echo -e "${RED}Error: File not found in trash.${NC}"
            fi
            ;;
        *)
            echo -e "${RED}Cannot undo this action type.${NC}"
            ;;
    esac
    
    # Remove last line from history
    sed -i '$d' "$HISTORY_FILE"
}

# Function: Display Header
display_header() {
    local h_freed=$(get_size_from_bytes $FREED_SPACE)
    echo -e "${CYAN}=== Mighty J. Pro Organizer ===${NC}"
    echo -e "${GREEN}Space Freed: $h_freed${NC} | ${BLUE}History: $HISTORY_FILE${NC}"
    echo -e "----------------------------------------"
}

# Startup Menu
clear
display_header
echo -e "${CYAN}What would you like to do?${NC}"
echo -e "  1) Start Organizing (Current Folder)"
echo -e "  2) Start Organizing (Custom Path)"
echo -e "  3) Undo Last Action"
echo -e "  4) View History"
echo -e "  5) Clear History & Trash"
echo -e "  q) Quit"
read -p "Selection: " init_choice

case $init_choice in
    1) SOURCE_DIR="." ;;
    2) read -e -p "Enter path: " SOURCE_DIR; SOURCE_DIR="${SOURCE_DIR/#\~/$HOME}" ;;
    3) undo_last; exit 0 ;;
    4) [ -f "$HISTORY_FILE" ] && cat "$HISTORY_FILE" || echo "No history."; exit 0 ;;
    5) rm "$HISTORY_FILE" 2>/dev/null; rm -rf "$TRASH_DIR"/* 2>/dev/null; echo "Cleaned."; exit 0 ;;
    q|Q) exit 0 ;;
    *) exit 0 ;;
esac

if [ ! -d "$SOURCE_DIR" ]; then echo "Invalid dir."; exit 1; fi
cd "$SOURCE_DIR" || exit 1

# ==========================================
# PHASE 1: DUPLICATES
# ==========================================
echo -e "\n${MAGENTA}Scanning for duplicates...${NC}"
declare -A file_hashes
tmp_hash_list=$(mktemp)
find . -maxdepth 1 -type f -exec md5sum {} + > "$tmp_hash_list"

declare -A duplicates
while read -r hash file; do
    file="${file#./}"
    if [[ -n "${file_hashes[$hash]}" ]]; then duplicates[$hash]+="|$file"; else file_hashes[$hash]="$file"; fi
done < "$tmp_hash_list"
rm "$tmp_hash_list"

for hash in "${!duplicates[@]}"; do
    master="${file_hashes[$hash]}"
    dupes_str="${duplicates[$hash]}"
    while true; do
        IFS='|' read -ra dupe_list <<< "$dupes_str"
        current_dupes=()
        for d in "${dupe_list[@]}"; do [ -f "$d" ] && current_dupes+=("$d"); done
        [ ${#current_dupes[@]} -eq 0 ] && break

        clear
        display_header
        echo -e "${RED}DUPLICATES DETECTED!${NC}"
        echo -e "${YELLOW}Master Copy:${NC} $master (${BLUE}$(get_size "$master")${NC})"
        echo -e "${YELLOW}Remaining duplicates:${NC}"
        for i in "${!current_dupes[@]}"; do echo -e "  $((i+1))) ${current_dupes[$i]} (${BLUE}$(get_size "${current_dupes[$i]}")${NC})"; done
        
        echo -e "\n${GREEN}Actions: o) OPEN  d) DELETE ALL  i) INDIVIDUAL  f) FINISH${NC}"
        read -p "Choice: " dup_choice
        case $dup_choice in
            o|O) [ -n "$OPENER" ] && $OPENER "$master" >/dev/null 2>&1 & ;;
            d|D)
                for d in "${current_dupes[@]}"; do
                    sz=$(stat -c %s "$d")
                    mv "$d" "$TRASH_DIR/" && FREED_SPACE=$((FREED_SPACE + sz))
                    log_action "DELETE" "$d" "$TRASH_DIR"
                done ;;
            i|I)
                for d in "${current_dupes[@]}"; do
                    read -p "Delete '$d'? (y/n): " confirm
                    if [[ "$confirm" =~ ^[Yy]$ ]]; then
                        sz=$(stat -c %s "$d")
                        mv "$d" "$TRASH_DIR/" && FREED_SPACE=$((FREED_SPACE + sz))
                        log_action "DELETE" "$d" "$TRASH_DIR"
                    fi
                done ;;
            f|F) break ;;
        esac
    done
done

# ==========================================
# PHASE 2: SORTING
# ==========================================
for file in *; do
    [ ! -f "$file" ] && continue
    clear
    display_header
    echo -e "${YELLOW}Current File:${NC} $file (${BLUE}$(get_size "$file")${NC})"
    if file "$file" | grep -q "text"; then head -n 5 "$file"; else echo -e "${BLUE}$(file -b "$file")${NC}"; fi
    
    while true; do
        folders=(*/)
        echo -e "\n${GREEN}Move to:${NC}"
        for i in "${!folders[@]}"; do echo -e "  $((i+1))) ${folders[$i]%/}"; done
        echo -e "  n) NEW folder  o) OPEN  s) SKIP  u) UNDO last  q) QUIT"
        
        read -p "Option: " choice
        case $choice in
            o|O) [ -n "$OPENER" ] && $OPENER "$file" >/dev/null 2>&1 & ;;
            n|N) read -p "Folder: " nf; mkdir -p "$nf"; mv "$file" "$nf"; log_action "MOVE" "$file" "$nf"; break ;;
            s|S) break ;;
            u|U) undo_last; echo "Press Enter to reload..."; read; break 2 ;;
            q|Q) exit 0 ;;
            [0-9]*)
                idx=$((choice - 1))
                if [ $idx -ge 0 ] && [ $idx -lt ${#folders[@]} ]; then
                    target="${folders[$idx]%/}"
                    mv "$file" "$target"; log_action "MOVE" "$file" "$target"; break
                fi ;;
        esac
    done
done
echo -e "\n${GREEN}Total freed: $(get_size_from_bytes $FREED_SPACE)${NC}"
