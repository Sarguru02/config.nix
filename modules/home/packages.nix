{ flake, pkgs, ... }:
let
  inherit (pkgs) lib;
  isDarwin = pkgs.stdenv.isDarwin;
in
{
  # Search for packages here: https://search.nixos.org/packages
  imports = [ flake.inputs.zmx.homeManagerModules.default ];
  home.packages = with pkgs; [
    omnix

    # Unix tools
    ripgrep # Better `grep`
    fd
    sd
    tree
    gnumake

    # Nix dev
    cachix
    nil # Nix language server
    nix-info
    nixpkgs-fmt


    # On ubuntu, we need this less for `man home-configuration.nix`'s pager to
    # work.
    less

    #these are done by me
    zsh-powerlevel10k
    tmux
    flake.self.packages.${system}.vopener
    flake.self.packages.${system}.zmx-select
    ledger
    flake.inputs.my-nvim.packages.${system}.default
    delta
    just
    flake.self.packages.${system}.jclaude

    signal-desktop
    wezterm
  ]
  # macOS-only packages
  ++ lib.optional isDarwin vlc-bin-universal
  ;

  programs = {
    # Better `cat`
    bat.enable = true;
    fzf = { 
      enable = true; 
      defaultOptions = [
        "--color=fg:#c0caf5,hl:#2ac3de,fg+:#c0caf5,bg+:#283457,hl+:#2ac3de
         --color=info:#7aa2f7,prompt:#2ac3de,pointer:#ff007c,marker:#ff5da0
         --color=spinner:#ff007c,header:#ff9e64,query:#c0caf5,border:#27a1b9
         --color=separator:#ff9e64,gutter:#283457"
      ];
    };
    jq.enable = true;
    btop.enable = true;
    # Tmate terminal sharing.
    tmate = {
      enable = true;
      #host = ""; #In case you wish to use a server other than tmate.io 
    };
    zmx = {
      enable = true;
      enableZshCompletions = true;
      package = flake.self.packages.${pkgs.system}.zmx;
    };
  };
}
