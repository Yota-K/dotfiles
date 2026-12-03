{ inputs
, pkgs
, ...
}:
let
  # CLI/TUI系
  cliTools = with pkgs; [
    bat
    curl
    delta
    direnv
    eza
    fish
    fishPlugins.pure
    fzf
    jq
    ripgrep
    tenv
    tflint
    tree-sitter
    vim-startuptime
    yazi
    zoxide
  ];

  # パブリッククラウド/コンテナ関連
  cloudTools = with pkgs; [
    aws-vault
    awscli2
    ctop
    ecspresso
    google-cloud-sdk
    google-cloud-sql-proxy
    # orbstack同梱のkubectlと衝突するため一時的に無効化。再有効化する場合はこの行を戻し、orbstackを `(lib.hiPrio orbstack)` に変更する
    # minikube
    ngrok
    orbstack
  ];

  # Editors
  editors = [
    pkgs.vim
    inputs.claude-code.packages.${pkgs.system}.default
    inputs.neovim-nightly-overlay.packages.${pkgs.system}.default
  ];

  # コードフォーマッタ
  formatters = with pkgs; [
    nixfmt-rfc-style
    stylua
  ];

  # Git関連ツール
  gitTools = with pkgs; [
    gh
    git
    gitflow
    lazygit
    gitleaks
  ];

  # プログラミング言語/ランタイム/バージョン管理/パッケージマネージャ
  # プロジェクトごとに切り替えが必要な言語に関してはmiseで管理している
  languages = with pkgs; [
    deno
    lua5_1
    mise
    perl
    php
    pyenv
    rustup
    uv
  ];

  # その他
  others = with pkgs; [
    google-chrome
    graphviz
    libssh2
    libzip
    vips
  ];

  # ターミナル関連
  terminals = with pkgs; [
    alacritty
    tmux
    zellij
  ];

  username = "public";
in
{
  nixpkgs = {
    config = {
      allowUnfree = true;
    };
  };

  nix = {
    settings = {
      # FlakesとNix commandをはNixの実験的機能なので、experimental-featuresフィールドに追加する
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
    };
    package = pkgs.nix;
  };

  home = {
    username = username;
    homeDirectory = "/Users/${username}";
    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    stateVersion = "24.05";
    packages =
      cliTools ++ cloudTools ++ editors ++ formatters ++ gitTools ++ languages ++ others ++ terminals;
  };

  programs.home-manager = {
    enable = true;
  };
}
