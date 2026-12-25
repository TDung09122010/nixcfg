{ pkgs, inputs, ... }:
{
  imports = [
    inputs.nix-index-database.homeModules.nix-index
  ];

  home.packages = with pkgs; [
    ripgrep
    fd
    bottom
  ];

  programs.fish = {
    enable = true;
    shellInit = ''
      if test -r /run/agenix/gh-token
        set -gx GH_TOKEN (cat /run/agenix/gh-token)
      end
    '';
  };

  programs.nix-index = {
    enable = true;
    enableFishIntegration = true;
  };
  programs.nix-index-database.comma.enable = true;
  }
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableFishIntegration = true;
  };

  programs.bat.enable = true;
  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
  };
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  }
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "TDung09122010";
        email = "94233824+TDung09122010@users.noreply.github.com";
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