# Add path so vcpkg works
vcpkgPath="$HOME/.local/share/vcpkg"
if [ -d "$vcpkgPath" ]; then
  export VCPKG_ROOT=$vcpkgPath
	export PATH="$PATH:$vcpkgPath"
fi

