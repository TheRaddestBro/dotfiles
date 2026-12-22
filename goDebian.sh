#!/bin/bash

if [[ "$(whoami)" == "root" ]]; then
  echo "It's not a good idea to install everything as root. Go make a sudo user!"
  exit 1
fi

echo "Ensuring dependencies are available..."
if [ ! -f /usr/bin/nala ]; then
  echo "Installing nala. It's superior to apt in every way. Use it instead! :)"
  sudo apt update && sudo apt install -y --show-progress nala curl
fi

echo "Setting up Homebrew..."
./brew/setupBrew.sh

echo "Installing Homebrew packages..."
# Homebrew gets added to the path in the zsh profile, so it won't be there just yet.
brewPath="/home/linuxbrew/.linuxbrew/bin"
if [ -d "$brewPath" ]; then
  export HOMEBREW_NO_ANALYTICS=1
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  brew install btop dust fastfetch fd fzf lazygit ripgrep stress tlrc eza
else
  echo "Unable to setup Homebrew path for this script"
fi

if [ -f /usr/bin/snap ]; then
  echo "Refreshing snaps..."
  sudo snap refresh
fi

echo "Installing APT packages..."
pushd helpers
./_installIfExists.sh aptitude clang cmake debian-goodies entr git pkg-config ninja-build powerline powertop stow sysstat tmux tmuxinator tree unzip wget zip zsh
popd
mkdir -p $HOME/.local/share

echo "Upgrading all other packages..."
sudo nala upgrade -y

echo "Installing oh-my-zsh"
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
sed -i 's/ZSH_THEME=\"robbyrussell\"/ZSH_THEME=\"powerlevel10k\/powerlevel10k\"/g' $HOME/.zshrc
# TODO: Add more OMZ plugins. (sublime sublime-merge themes vscode)
sed -i 's/plugins=\(.*\)/plugins=(battery git tmux tmuxinator)/g' $HOME/.zshrc

echo "Making zsh the default shell (You might need to provide credentials for this)..."
sudo chsh -s $(which zsh) $(whoami)

echo "Setting up the rest of the dotfiles..."
./setupStows.sh

echo "Updating tldr results..."
tldr -u

echo "Done! Now, you can run logout/login and configure the powerlevel10k theme. Happy typing!"
