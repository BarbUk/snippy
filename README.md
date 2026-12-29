# Snippy

A snippet manager for Linux with experimental macOS support.

![snippy](img/snippy.png)

## Overview

Snippy is a versatile command-line snippet manager that seamlessly integrates with your desktop environment to provide quick access to frequently used text snippets, commands, and templates.

<details>
<summary>Table of Contents</summary>

## Table of Contents

- [Installation](#installation)
  - [Arch Linux](#arch-linux)
  - [Nix](#nix)
  - [macOS](#macos)
  - [Manual Installation](#manual-installation)
  - [Prerequisites](#prerequisites)
  - [Initial Setup](#initial-setup)
- [Features](#features)
  - [Intelligent Clipboard Management](#intelligent-clipboard-management)
  - [Smart Cursor Positioning](#smart-cursor-positioning)
  - [Dynamic Content Processing](#dynamic-content-processing)
  - [Snippet Headers](#snippet-headers)
  - [Visual Organization](#visual-organization)
- [Usage](#usage)
  - [Command Line Interface](#command-line-interface)
  - [Examples](#examples)
  - [Bash Completion](#bash-completion)
- [Creating Snippets](#creating-snippets)
  - [Basic Snippet](#basic-snippet)
  - [Snippet with Variables](#snippet-with-variables)
  - [Snippet with Placeholders](#snippet-with-placeholders)
  - [Executable Snippet](#executable-snippet)
  - [Script Snippet](#script-snippet)
  - [No-Parse Snippet](#no-parse-snippet)
  - [Rich Snippet (HTML)](#rich-snippet-html)
  - [Manage Snippets via Home Manager](#manage-snippets-via-home-manager)
- [Keyboard Shortcuts](#keyboard-shortcuts)
- [Platform Support](#platform-support)
  - [Display Servers](#display-servers)
  - [Desktop Environments](#desktop-environments)
- [Configuration](#configuration)
  - [Environment Variables](#environment-variables)
  - [Snippet Location](#snippet-location)
- [Contributing](#contributing)
- [License](#license)
- [Acknowledgments](#acknowledgments)

</details>

## Installation

### Arch Linux

[![snippy on AUR](https://img.shields.io/aur/version/snippy-snippet?label=snippy-snippet)](https://aur.archlinux.org/packages/snippy-snippet/)

Snippy is available in the [AUR](https://wiki.archlinux.org/index.php/Arch_User_Repository) as [snippy-snippet](https://aur.archlinux.org/packages/snippy-snippet/).

Install using your preferred [AUR helper](https://wiki.archlinux.org/index.php/AUR_helpers):

```bash
yay -S snippy-snippet
```

### Nix

The flake provides home manager modules with options to enable wayland / x11 support.

Add it to your flake inputs

```nix
snippy = {
  url = "github:BarbUk/snippy";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Import the home manager module

```nix
imports = [
  inputs.snippy.homeManagerModule
];

# Or add it to shared modules
sharedModules = [
  snippy.homeManagerModule
];
```

Enable it in your home configuration

```nix
programs.snippy.enable = true;

# Explicitly disable Wayland / X11 support
# Defaults to installing both dependencies
programs.snippy.enableWayland = false;
programs.snippy.enableX11 = false;
```

The Nix flake supports `x86_64-linux` and `aarch64-linux`. On macOS, use the manual setup below.

### macOS

From a checkout of this repository, install the dependencies with Homebrew and copy Snippy into your user bin directory:

```bash
brew install bash fzf gawk gettext jq choose-gui
export PATH="$(brew --prefix)/bin:$(brew --prefix gettext)/bin:$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.local/bin"
install -m 755 snippy "$HOME/.local/bin/snippy"
snippy cli
```

Use the same `PATH` in your shell and shortcut launcher so `/usr/bin/env bash` finds Bash 4 or newer. The system Bash on older installations lacks `mapfile`.

- `snippy cli` uses `fzf` and copies the selection with `pbcopy`. It works without the `choose-gui` package or Accessibility access.
- Bind `snippy gui` to a shortcut to select a snippet with [choose](https://github.com/chipsenkbeil/choose). Snippy waits for the original app to regain focus before sending Command+V. If prompted, allow the launcher to control System Events and grant it [Accessibility access](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac) in System Settings → Privacy & Security.
- GUI mode restores the text returned by `pbpaste`. Other clipboard formats, including images, may be lost. Rich snippets are converted from HTML to RTF with `textutil`. The icon, sorting and Ctrl+Return options are specific to rofi.

### Manual Installation

**For local user installation:**

```bash
curl -fsSL https://github.com/barbuk/snippy/releases/latest/download/snippy \
  --create-dirs --output ~/.bin/snippy
chmod +x ~/.bin/snippy
```

Ensure `~/.bin` is in your `PATH`.

**For system-wide installation on Linux:**

```bash
sudo curl -fsSL https://github.com/barbuk/snippy/releases/latest/download/snippy \
  --output /usr/bin/snippy
sudo chmod +x /usr/bin/snippy
```

### Initial Setup

On first run, Snippy will automatically create the configuration directory at `~/.config/snippy` with a sample snippet.

<details>
<summary>Prerequisites</summary>

### Prerequisites

Snippy requires the following dependencies to be installed:

**Core dependencies:**

- Bash 4 or newer
- `fzf` - Command-line fuzzy finder
- `jq` - JSON processor
- `gettext` - Required for `envsubst` (variable expansion)
- `gawk` and `perl` - Text processing
- `rofi` - Application launcher and menu on Linux

**For X11:**

- `xsel` - Command-line clipboard utility
- `xclip` - Clipboard interface
- `xdotool` - X11 automation tool

**For Wayland:**

- `wl-clipboard` (`wl-copy` and `wl-paste`)
- `wtype` - Text input automation (for Sway, Hyprland, Niri)
- `dotool` - Text input automation (required for KDE Plasma and GNOME)
- `wofi` - Application launcher and menu (used on GNOME instead of `rofi`)

**Optional (for enhanced features):**

- `bat` or `highlight` - Syntax highlighting in preview

</details>

### Debian / Ubuntu

```bash
# Base deps
sudo apt install rofi fzf jq gettext-base perl gawk

# For wayland (Sway, Hyprland, Niri)
sudo apt install wtype wl-clipboard

# For GNOME on Wayland
sudo apt install wofi

# For KDE / GNOME on Wayland
# dotool can be compiled from source (https://git.sr.ht/~geb/dotool)

# For X11
sudo apt install xsel xclip xdotool
```

### Fedora

```bash
# Base deps
sudo dnf install rofi fzf jq gettext perl

# For wayland (Sway, Hyprland, Niri)
sudo dnf install wtype wl-clipboard

# For GNOME on Wayland
sudo dnf install wofi

# For KDE / GNOME on Wayland
# dotool is available via Copr or can be compiled from source

# For X11
sudo dnf install xsel xclip xdotool
```

### Archlinux

```bash
# Base deps
sudo pacman -Sy rofi fzf jq gettext perl

# For wayland (Sway, Hyprland, Niri)
sudo pacman -Sy wtype wl-clipboard

# For GNOME on Wayland
sudo pacman -Sy wofi

# For KDE / GNOME on Wayland (dotool from AUR)
yay -S dotool

# For X11
sudo pacman -Sy xsel xclip xdotool
```

## Features

### Intelligent Clipboard Management

Snippy provides advanced clipboard handling that preserves your workflow:

- **Automatic clipboard restoration** - Your original clipboard content is automatically restored after pasting a snippet
- **Dynamic clipboard integration** - Use `{clipboard}` placeholder to embed current clipboard content into snippets

<sub>`~/.config/snippy/create\ database`</sub>

```mysql
CREATE DATABASE `{clipboard}` CHARACTER SET utf8 COLLATE utf8_general_ci;
```

- **URL-encoded clipboard** - Use `{clipboard_urlencode}` for web-safe clipboard content

<sub>`~/.config/snippy/cached\ url`</sub>

```text
https://cachedview.nl/#{clipboard_urlencode}
```

### Smart Cursor Positioning

Control exactly where the cursor lands after snippet insertion using the `{cursor}` placeholder:

**Single-line positioning:**

<sub>`~/.config/snippy/pre`</sub>

```html
<pre>{cursor}</pre>
```

**Multi-line positioning:**

<sub>`~/.config/snippy/pre\ multiline`</sub>

```html
<pre>
  {cursor}
</pre>
```

Snippy intelligently handles cursor movement in both CLI and GUI contexts, including special support for Vim.

### Dynamic Content Processing

**Variable expansion:**
Snippy processes snippets through a bash-like template engine, allowing you to use variables and command substitution:

<sub>`~/.config/snippy/date\ and\ user`</sub>

```bash
Current date: $(date +%Y-%m-%d)
Username: $USER
```

**Command execution:**
Snippets starting with `$` are executed as commands, and their output is pasted:

<sub>`~/.config/snippy/date`</sub>

```bash
$(date +%Y-%m-%d-%Hh%Mm%S)
```

**Script execution:**
Bash scripts stored in `$snippets_directory/scripts` are automatically executed when selected.

**Raw content mode:**
Use `Ctrl+Return` to paste the snippet source code instead of its processed output.

### Snippet Headers

Control snippet behavior with special headers:

- `##noparse` - Disable variable expansion and command execution

- `##bash` - Enable full Bash expansion (variables and command substitution). **Use only for trusted snippets.**

<sub>`~/.config/snippy/cmd\ last\ month`</sub>

```bash
##noparse
date --date="$(date +%F) -1 month" +%F
```

- `##tmpfile` - Create a tempfile accessible via `$tmpfile` variable

<sub>`~/.config/snippy/test\ tmpfile`</sub>

```bash
##tmpfile
$(xsel -b > $tmpfile; cat $tmpfile)
```

- `##richsnippet` - Enable HTML clipboard support for rich text pasting

<sub>`~/.config/snippy/test\ html`</sub>

```bash
##richsnippet
<strong>should be pasted as strong</strong>
```

### Visual Organization

Organize your snippets with directory-based categorization. The top-level directory name is used as an icon identifier in rofi:

```text
terminal/
├── commands/
│   └── date
└── scripts/
    └── backup
```

![icons](img/icons.png)

## Usage

### Command Line Interface

```bash
/usr/bin/snippy-snippet 1.0.11

Usage:
  /usr/bin/snippy-snippet [OPTION] ACTION
  Snippy snippets manager

Snippet location
  ~/.config/snippy

Options
  -h, --help 		Show help
  -s, --sort true|false Sort snippet in rofi
  -m, --sorting-method 	fzf (default) or levenshtein

Actions
  gui 		Browse snippet and paste it in the focused window (default)
  cli 		list snippet in cli mode, only copy snippet in the paste buffer
  edit 		Browse snippet and edit it
  add <name> 	Add a new snippet
  list 		list snippet
  cat 		list category
  completion 	bash completion. Use it with: eval "$(snippy completion)"
```

### Examples

**Browse and paste snippets (GUI mode):**

```bash
snippy
# or explicitly
snippy gui
```

**Use it directly inside rofi:**

If you already have a keybinding for rofi, you can add snippy as a mod, it will autodetect rofi:

```bash
rofi -theme-str 'element-icon { size: 3ch;}' -combi-modi 'snippets:snippy' -show combi -modi combi
```

**Browse snippets in terminal:**

```bash
snippy cli
```

**Create a new snippet:**

```bash
snippy add database/mysql-create
```

**Edit an existing snippet:**

```bash
snippy edit
```

**List all snippets:**

```bash
snippy list
```

### Bash Completion

Enable tab completion for Snippy commands and options by adding this line to your `~/.bashrc`:

```bash
eval "$(snippy completion)"
```

## Creating Snippets

Snippets are stored as plain text files in `~/.config/snippy`. The directory structure you create becomes your snippet organization system.

### Basic Snippet

Create a file with your desired content:

```bash
mkdir -p ~/.config/snippy/greetings
echo "Hello from Snippy!" > ~/.config/snippy/greetings/hello
```

### Snippet with Variables

Use bash variable expansion and command substitution:

```bash
mkdir -p ~/.config/snippy/dates
cat > ~/.config/snippy/dates/current-datetime << 'EOF'
Current date and time: $(date '+%Y-%m-%d %H:%M:%S')
User: $USER
EOF
```

### Snippet with Placeholders

Use Snippy's special placeholders:

```bash
mkdir -p ~/.config/snippy/sql
cat > ~/.config/snippy/sql/create-database << 'EOF'
CREATE DATABASE `{clipboard}`
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE `{clipboard}`;
{cursor}
EOF
```

### Executable Snippet

Create a snippet that executes a command:

```bash
echo '$(date +%Y-%m-%d-%Hh%Mm%S)' > ~/.config/snippy/dates/timestamp
```

### Script Snippet

Create an executable bash script in the `scripts` directory:

```bash
mkdir -p ~/.config/snippy/scripts
cat > ~/.config/snippy/scripts/system-info << 'EOF'
#!/bin/bash
echo "System Information"
echo "=================="
echo "Hostname: $(hostname)"
echo "Kernel: $(uname -r)"
echo "Uptime: $(uptime -p)"
EOF
```

### No-Parse Snippet

Prevent processing of special characters:

```bash
cat > ~/.config/snippy/examples/raw << 'EOF'
##noparse
This will be pasted as-is: $(date) $USER {cursor} {clipboard}
EOF
```

### Rich Snippet (HTML)

Enable HTML clipboard support:

```bash
cat > ~/.config/snippy/html/bold-text << 'EOF'
##richsnippet
<strong>{clipboard}</strong>
EOF
```

### Manage snippets via Home Manager

Snippets can be managed from the provided home manager module. Simply add the snippets to `programs.snippy.snippets`. For example, the following will create a snippet in `$HOME/.config/snippy/snippet/test`:

```nix
programs.snippy.snippets."snippet/test" = ''
  Hello from home manager snippet!
'';
```

## Keyboard Shortcuts

When using GUI mode with rofi:

- **Enter** - Paste processed snippet (variables expanded, commands executed)
- **Ctrl+Return** - Paste raw snippet content without processing
- **Escape** - Cancel snippet selection

When using GUI mode with wofi (on GNOME):

- **Enter** - Paste processed snippet
- **Escape** - Cancel snippet selection

## Platform Support

### Display Servers

- **X11** - Full support with `xdotool`, `xsel`, and `xclip`
- **Wayland** - Full support with `wl-clipboard`, `wtype` (wlroots compositors), and `dotool` (KDE Plasma and GNOME)
- **macOS** - Experimental [manual setup](#macos) with `choose`, `pbcopy`, `pbpaste` and `osascript`

### Desktop Environments

Snippy has been tested and works with:

- **Wayland compositors and desktop environments:**

  - Sway (uses `wtype` and `rofi`)
  - Hyprland (uses `wtype` and `rofi`)
  - Niri (uses `wtype` and `rofi`)
  - KDE Plasma (uses `dotool` and `rofi`)
  - GNOME (uses `dotool` and `wofi`)

- **X11 window managers:**

  - All X11 window managers and desktop environments should be supported

## Configuration

Snippy uses a convention-over-configuration approach. Most behavior is controlled through snippet headers and directory structure rather than configuration files.

### Environment Variables

- `XDG_CONFIG_HOME` - If set, snippets are stored in `$XDG_CONFIG_HOME/snippy`
- `EDITOR` - Used for editing snippets (defaults to `vim`)

### Snippet Location

Default: `~/.config/snippy`

You can organize snippets in subdirectories. The top-level directory name is used as the icon identifier in rofi.

## Contributing

Contributions are welcome! Here are ways you can help:

- Report bugs and request features via [GitHub Issues](https://github.com/barbuk/snippy/issues)
- Submit pull requests for bug fixes and enhancements
- Improve documentation
- Share your snippet collections and use cases

## License

Snippy is licensed under the [GNU General Public License v3.0](LICENSE).

## Acknowledgments

Snippy builds upon the work of several contributors:

- **barbuk** - Current maintainer ([GitHub](https://github.com/barbuk))
- **opennomad** - Major enhancements ([Gist](https://gist.github.com/opennomad/15c4d624dce99066a82d))
- **mhwombat** - Original concept ([Arch Linux Forums](https://bbs.archlinux.org/viewtopic.php?id=71938&p=2))
- **sessy** - Initial implementation ([Arch Linux Forums](https://bbs.archlinux.org/viewtopic.php?id=71938))

Special thanks to the open-source community for the excellent tools that make Snippy possible: rofi, fzf, and all the clipboard and automation utilities.
