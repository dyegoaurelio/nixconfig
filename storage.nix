# Desktop storage. Keep application paths independent of physical volumes.
let
  a400_960gb = "/mnt/volumes/a400-960gb"; # Kingston A400 960 GB
  nv3_1tb = "/mnt/volumes/nv3-1tb"; # Kingston NV3
  a400_480gb = "/mnt/volumes/a400-480gb"; # Kingston A400 480 GB

  bind = volume: relativePath: {
    device = if relativePath == "" then volume else "${volume}/${relativePath}";
    fsType = "none";
    options = [ "bind" "x-gvfs-hide" ];
    depends = [ volume ];
  };
  ext4 = uuid: {
    device = "/dev/disk/by-uuid/${uuid}";
    fsType = "ext4";
  };
in
{
  systemd.tmpfiles.rules = [
    "z ${a400_960gb} 0700 root root -"
    "z ${nv3_1tb} 0700 root root -"
    "z ${a400_480gb} 0700 root root -"
    "z /home/dyego/Downloads 0700 dyego users -"
  ] ++ map (name: "z /mnt/data/${name} 0700 dyego users -") [
    "games" "media" "files" "torrents"
  ];

  # Kingston NV2
  swapDevices = [
    { device = "/dev/disk/by-uuid/40d2bb92-39f0-4990-992b-268d3af91dad"; }
  ];

  fileSystems = {
    "/" = ext4 "90557c5c-efd2-4cc1-a777-7e7739ac6ed7";
    "/boot" = {
      device = "/dev/disk/by-uuid/FB3C-AB06";
      fsType = "vfat";
      options = [ "fmask=0022" "dmask=0022" ];
    };

    "${a400_960gb}" = ext4 "0970eec9-ed5f-4f13-a884-fa5c1e6c132f";
    "${nv3_1tb}" = ext4 "8103468f-bbf8-4bc5-8dd5-54de88ce54b7";
    "${a400_480gb}" = ext4 "7fa555e7-f7b2-4cbb-b912-1c428712b4e0";

    # Agent workspaces and global scratch
    "/home/agent" = bind nv3_1tb "agent";
    "/home/pagent" = bind nv3_1tb "pagent";
    "/tmp" = bind nv3_1tb "tmp";

    # Personal and application storage
    "/home/dyego/Downloads" = bind a400_480gb "downloads";
    "/mnt/data/games" = bind a400_960gb "games";
    "/mnt/data/media" = bind a400_960gb "media";
    "/mnt/data/files" = bind a400_960gb "files";
    "/mnt/data/torrents" = bind a400_480gb "torrents";
  };
}
