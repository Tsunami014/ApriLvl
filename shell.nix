{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  packages = with pkgs; [
    python313
    python313Packages.pip
    git
  ];

  shellHook = ''
    export venvFold=".venv"
    if [ ! -d "$venvFold" ]; then
      echo "Venv does not exist, creating..."
      python3 -m venv "$venvFold"
      echo "*" > "$venvFold/.gitignore"
    fi
    echo "Loading python config..."
    source "$venvFold/bin/activate"
    pip install "git+https://github.com/Tsunami014/Apricot.git"
  '';
}
