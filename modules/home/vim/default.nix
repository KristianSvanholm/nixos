{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.nvf.homeModules.default
    ./plugins.nix
  ];

  home.packages = with pkgs; [
    fd
    ripgrep
  ];

  programs.nvf = {
    enable = true;
    settings.vim = {
      keymaps = [
        {
          key = "<leader>o";
          mode = "n";
          action = ":Oil --float <CR>";
        }
      ];
      clipboard = {
        enable = true;
        registers = "unnamedplus";
      };
      extraPlugins.neovim-ayu = {
        package = pkgs.vimPlugins.neovim-ayu;
        setup = ''
          require("ayu").setup({})
          vim.cmd.colorscheme("ayu-dark")
        '';
      };

      options.signcolumn = "yes";
      options.shiftwidth = 4;
      options.wrap = false;
    };
  };
}
