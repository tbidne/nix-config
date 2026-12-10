{ inputs }:

{
  environment.systemPackages = with inputs.pkgs; [
    # core
    brave
    chromium
    firefox
    gimp
    google-chrome
    haruna
    pavucontrol

    # For emailing books to kindle, set up sharing by email with email server:
    #
    # hostname: smtp.gmail.com
    # username: <email>
    # password: <app password>
    # encryption: tls
    calibre

    # Hotspot. Not strictly necessary for calibre, but makes it easy to
    # allow kindle to connect to this laptop's wifi.
    linux-wifi-hotspot

    # social
    mumble
    slack
    teams-for-linux
    zoom-us

    # doc editing
    gpxsee # gpx file viewer
    pandoc
    qpdf
    texliveSmall # Or texliveFull, texliveBasic...

    # dev
    avro-tools
    awscli2
    aws-vault
    dbeaver-bin
    entr
    git
    gnumake
    jq
    lua
    onefetch
    ruby
    sqitchPg
    sqlite
    vim
    vscodium

    # iphone
    libimobiledevice # idevicepair
    ifuse

    # my projects
    (inputs.src2pkg inputs.cabal-monitor)
    (inputs.src2pkg inputs.charon)
    (inputs.src2pkg inputs.git-search)
    (inputs.src2pkg inputs.kairos)
    (inputs.src2pkg inputs.navi)
    (inputs.src2pkg inputs.pacer)
    (inputs.src2pkg inputs.path-size)
    (inputs.src2pkg inputs.pythia)
    (inputs.src2pkg inputs.shrun)
    (inputs.src2pkg inputs.todo)

    # network utils
    tcpdump
    traceroute
    whois

    # search utils
    fd
    fzf
    ripgrep

    # terminals
    kitty
    tmux

    # misc utils
    acpi
    bottom # alternative to htop, gotop, top, etc.
    dig
    fastfetch # neofetch is unmaintained, apparently
    file
    gnupg
    gotop
    libnotify
    lm_sensors
    lsof
    nix-prefetch-git
    openssl
    # Not my first choice since this is an unofficial fork, but for when
    # I need to work with them. Hopefully we get the real 7zip in nixpkgs
    # eventually.
    p7zip
    pv
    rclone # pcloud
    tree
    unzip
    xclip
    zip
    zstd

    # reading ntfs drives
    # e.g. sudo mount -t ntfs /dev/sda2 ~/Mnt
    ntfs3g
  ];

  # NOTE: [GPG]
  #
  # On rebuilding my system and trying to commit the changes, I encountered
  # a gpg error, "gpg: signing failed: No pinentry".
  #
  # I tried two ways to resolve this i.e.
  #
  #   - adding pinentry-qt to systemPackages
  #   - programs.gnupg.agent.pinentryPackage = inputs.pkgs.pinentry-qt
  #
  # While they added pinentry to the path, they didn't fix the error.
  # What did, was running 'gpgconf --kill gpg-agent', courtesy of the
  # following:
  #
  #   https://superuser.com/questions/1628782/gpg-signing-failed-no-pinentry
  #
  # So it seems we don't need to add pinentry manually.
  programs.gnupg.agent.enable = true;

  virtualisation.docker.enable = true;
}
