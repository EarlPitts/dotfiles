{ ... }:

let
  ghostty = "exec-and-forget open -n /Applications/Ghostty.app";

  workspaceKeys = builtins.listToAttrs (
    builtins.concatMap (
      n:
      let
        key = toString (if n == 10 then 0 else n);
        ws = toString n;
      in
      [
        {
          name = "alt-${key}";
          value = "workspace ${ws}";
        }
        {
          name = "alt-shift-${key}";
          value = "move-node-to-workspace ${ws}";
        }
      ]
    ) (builtins.genList (i: i + 1) 10)
  );
in
{
  programs.aerospace = {
    enable = true;
    launchd.enable = true;

    settings = {
      enable-normalization-flatten-containers = false;
      enable-normalization-opposite-orientation-for-nested-containers = false;

      on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];

      mode.main.binding = {
        alt-enter = ghostty;
        alt-shift-enter = "${ghostty} --args -e ssh ben";
        cmd-e = "${ghostty} --args -e zsh -ic ranger";

        alt-h = "focus left";
        alt-j = "focus down";
        alt-k = "focus up";
        alt-l = "focus right";
        alt-n = "focus left";
        alt-p = "focus right";

        alt-shift-h = "move left";
        alt-shift-j = "move down";
        alt-shift-k = "move up";
        alt-shift-l = "move right";

        alt-ctrl-k = "move-workspace-to-monitor prev";
        alt-ctrl-j = "move-workspace-to-monitor next";

        alt-s = "split horizontal";
        alt-v = "split vertical";
        alt-f = "fullscreen";
        alt-shift-q = "close";

        alt-w = "layout h_accordion";
        alt-e = "layout tiles horizontal vertical";
        alt-shift-space = "layout floating tiling";

        alt-shift-p = "exec-and-forget $HOME/.config/choose/passes";

        alt-shift-r = "reload-config";
        alt-r = "mode resize";
      }
      // workspaceKeys;

      mode.resize.binding = {
        h = "resize width -50";
        j = "resize height +50";
        k = "resize height -50";
        l = "resize width +50";
        esc = "mode main";
      };
    };
  };
}
