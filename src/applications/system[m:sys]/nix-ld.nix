{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    nix-ld
  ];
  # -- nix-ld (run unpatched binaries)
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # -- default libraries
      zlib
      zstd
      stdenv.cc.cc
      curl
      openssl
      attr
      libssh
      bzip2
      libxml2
      acl
      libsodium
      xz
      systemd

      # -- X11 / graphics stack
      libx11
      libxcomposite
      libxtst
      libxrandr
      libxext
      libxfixes
      libxdamage
      libxshmfence
      libxxf86vm
      libxinerama
      libxcursor
      libxrender
      libxscrnsaver
      libxi
      libsm
      libice
      libxt
      libxmu
      libxft
      libxcb

      # -- OpenGL / Mesa
      libGL
      libGLU
      libgbm
      libdrm
      libvdpau
      libva
      libelf
      glew_1_10
      freeglut

      # -- GTK / GLib
      glib
      gtk3
      pango
      cairo
      atk
      gdk-pixbuf
      fontconfig
      freetype
      gsettings-desktop-schemas
      libnotify
      librsvg

      # -- audio / video
      pipewire
      alsa-lib
      ffmpeg
      flac
      libogg
      libvorbis
      libtheora
      libvpx
      libsamplerate
      speex

      # -- SDL
      SDL2
      SDL2_image
      SDL2_ttf
      SDL2_mixer
      SDL
      SDL_image
      SDL_ttf
      SDL_mixer

      # -- system / runtime
      coreutils
      pciutils
      util-linux
      dbus
      dbus-glib
      expat
      icu
      cups
      libcap
      libusb1
      nspr
      nss
      networkmanager
      zenity

      # -- Vulkan
      vulkan-loader

      # -- image formats
      libjpeg
      libpng
      libtiff
      pixman

      # -- misc
      libidn
      tbb
      libmikmod
      libudev0-shim
      libxkbcommon
      libcanberra
      libcaca
      libgcrypt

      # -- legacy / compatibility
      libxcrypt
      libxcrypt-legacy

      # -- AppImage support
      fuse
      e2fsprogs
    ];
  };
}
