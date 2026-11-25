{ ... }:

{
  programs.zathura = {
    enable = true;
    options = {
      selection-clipboard = "clipboard";
    };
    mappings = {
      w = "scroll half-up";
      e = "scroll half-down";
    };
  };
}
