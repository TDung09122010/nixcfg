{ pkgs, inputs, ... }:
{
  imports = [
    inputs.nix-index-database.hmModules.nix-index
  ];

  home.packages = with pkgs; [
    ripgrep
    fd
    bottom
  ];

  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.bat.enable = true;
  programs.fzf.enable = true;
  programs.zoxide.enable = true;

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "TDung09122010";
        email = "tangthedung@outlook.com";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      alias = {
        st = "status -sb";
        lg = "log --oneline --graph --decorate -n 20";
        co = "checkout";
        cm = "commit -m";
        amend = "commit --amend --no-edit";
      };
    };
  };
}