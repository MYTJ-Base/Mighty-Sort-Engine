# Mighty-Sort 🚀

A professional, interactive command-line file organizer for Linux and macOS. **Mighty-Sort** helps you clean up digital clutter by combining content-aware duplicate detection with an interactive sorting workflow.

## ✨ Features

- **Content-Aware Deduplication**: Uses MD5 hashing to find identical files, even if they have different names.
- **Interactive Sorting**: Walk through files one-by-one and decide their fate.
- **Integrated Previews**: View text files directly in the terminal or open any file (Images, PDFs, etc.) in your system's default application.
- **Safety First (Undo)**: Accidental deletion? Use the Undo feature to restore files from the private trash.
- **Space Metrics**: Real-time tracking of how much disk space you've freed during your session.
- **Action History**: All moves and deletions are logged for future reference.

## 📂 Project Structure

```text
Mighty-Sort/
├── bin/
│   └── mighty-sort.sh   # Main executable script
├── docs/
│   └── USAGE.md         # Detailed user guide
├── LICENSE              # MIT License
├── README.md            # Project overview
└── install.sh           # Automated installation script
```

## 🚀 Installation

1. **Clone or Download** the project:
   ```bash
   mkdir -p ~/Mighty-Sort
   # (Copy the files into this directory)
   ```

2. **Run the Installer**:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
   *This will add the `mighty-sort` alias to your shell configuration.*

3. **Reload your shell**:
   ```bash
   source ~/.zshrc  # or ~/.bashrc
   ```

## 🛠 Usage

Simply type the command from any directory:

```bash
mighty-sort
```

### Options:
- **`o`**: Open the current file in your default viewer.
- **`n`**: Create a new folder and move the file there.
- **`u`**: Undo the last move or deletion.
- **`f`**: Finish the current phase.

## 🛡 License

Distributed under the MIT License. See `LICENSE` for more information.

---
*Created by Mighty J. - Stay Organized, Stay Mighty.*
