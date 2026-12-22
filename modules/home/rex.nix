{
  inputs,
  pkgs,
  config,
  lib,
  ...
}: {
  imports = [inputs.rex.homeManagerModules.default];

  services.rex = {
    enable = true;
    extraListen = ["tailnet://:7297"];
  };

  programs.rex.config = ''
    rex.bind("ctrl+h", "pane.focus.left")
    rex.bind("ctrl+j", "pane.focus.down")
    rex.bind("ctrl+k", "pane.focus.up")
    rex.bind("ctrl+l", "pane.focus.right")
    rex.bind("ctrl+[Semicolon]", "pane.send_key", { key = "ctrl+l" })
    rex.bind("ctrl+space", "session.switch")
    rex.bind("ctrl+v", "pane.split.right")
    rex.bind("ctrl+s", "pane.split.down")

    rex.action{
      name = "tab_cycle",
      title = "Cycle tabs with wraparound",
      args = { step = "integer" },
      run = function(ctx, args)
        local view = rex.session.view{}
        local windows = view and view.windows or {}
        local n = #windows
        if n == 0 then return end
        local current = 1
        for i, w in ipairs(windows) do
          if w.window_id == view.active_window_id then current = i end
        end
        local target = (current - 1 + args.step) % n + 1
        rex.client.queue("client.tab.goto", { index = target })
      end,
    }

    rex.bind("ctrl+t", "client.tab.new")
    rex.bind("ctrl+w", "pane.close")
    rex.bind("ctrl+,", "client.tab.rename")
    rex.bind("ctrl+tab", "tab_cycle", { step = 1 })
    rex.bind("ctrl+shift+tab", "tab_cycle", { step = -1 })
  '';

  home.activation.rexConfigReload = lib.hm.dag.entryAfter ["linkGeneration"] ''
    XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}" $DRY_RUN_CMD ${config.programs.rex.package}/bin/rex config reload --autostart=false >/dev/null 2>&1 || true
  '';

  home.packages = [inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default];
}
