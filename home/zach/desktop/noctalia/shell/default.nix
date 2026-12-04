{
  imports = [
    ./animation.nix
    ./screenshot.nix
  ];

  programs.noctalia.settings.shell = {
    avatar_path = ../../../../../assets/avatar.png;
    polkit_agent = true;
  };
}
