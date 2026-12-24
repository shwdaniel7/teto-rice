# Neovim com tudo que o LazyVim precisa. O Mason baixa binarios que nao rodam no NixOS, entao as ferramentas vem do Nix.
# Outra linguagem: ponha o servidor dela aqui, o "extra" em ~/.config/nvim/lua/config/lazy.lua e rode teto atualizar
{ lib, symlinkJoin, makeWrapper, neovim, gcc, gnumake, tree-sitter, git, curl, gnutar, gzip, unzip, ripgrep, fd, fzf, lazygit, wl-clipboard
, lua-language-server, stylua, nil, nixfmt, bash-language-server, shfmt, shellcheck, vtsls, pyright, ruff, vscode-langservers-extracted }:
symlinkJoin {
  name = "teto-nvim";
  paths = [ neovim ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/nvim --suffix PATH : ${lib.makeBinPath [
      gcc gnumake tree-sitter git curl gnutar gzip unzip ripgrep fd fzf lazygit wl-clipboard
      lua-language-server stylua nil nixfmt bash-language-server shfmt shellcheck vtsls pyright ruff vscode-langservers-extracted
    ]}
    rm -f $out/share/applications/nvim.desktop
  '';
}
