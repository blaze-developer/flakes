{pkgs, ...}: {
  imports = [./hardware-configuration.nix ../../configuration.nix];

  networking.hostName = "joker";

  services.thermald.enable = true;

  drivers = {
    nvidia.enable = true;
    bluetooth.enable = true;
  };

  suites.robotics.enable = true;
  suites.gaming.enable = true;
  suites.music.enable = true;

  # Test solution for touchpad
  # systemd.services.touchpad-mode = {
  #   wantedBy = [ "multi-user.target" ];
  #   serviceConfig = { Restart = "always"; RestartSec = 1; };
  #   script = ''
  #     exec ${pkgs.python3}/bin/python3 - <<'EOF'
  #     import fcntl, glob, os, time
  #     dev = next("/dev/" + p.split("/")[4] for p in glob.glob("/sys/class/hidraw/*/device/uevent") if "00002C2F:00000025" in open(p).read().upper())
  #     fd = os.open(dev, os.O_RDWR)
  #     while True:
  #         if os.read(fd, 64)[0] == 2:  # mouse report = pad fell out of touchpad mode
  #             for r in (4, 6):
  #                 fcntl.ioctl(fd, 0xC0024806, bytearray([r, 3]), True)
  #             time.sleep(0.3)
  #     EOF
  #   '';
  # };

  system.stateVersion = "25.11";
}
