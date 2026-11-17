{ pkgs, ... }:
{
  # Python pyenv FHS environment to access old python versions or use uv
  uv =
    (pkgs.buildFHSEnv {
      name = "pyenv FHS";
      targetPkgs =
        let
          buildPkgs = with pkgs; [
            # Build libraries
            zlib
            libffi
            readline
            bzip2
            openssl
            xz
            sqlite
            ncurses
            tk

            # Display libraries
            libX11
            libGLU
            libGL

            # PyGObject dependencies (matplotlib GTK backends)
            cairo
            libxcb
            glib
            gobject-introspection
            gtk3
            glibc

            # Stuff for GraphConf
            libxrender
            libxext
            expat
          ];
        in
        pkgs:
        (with pkgs; [
          uv
          pkg-config

          # PyGobject
          xorgproto

          glib-networking
          gsettings-desktop-schemas

          # Typelibs loaded by the GTK3 backend
          pango
          gdk-pixbuf
          harfbuzz
          atk

          # Runtime libraries of the PyQt6 / PySide6 wheels (matplotlib Qt backend)
          fontconfig
          freetype
          dbus
          libdrm
          wayland
          libxkbcommon
          libxcb-cursor
          libxcb-wm
          libxcb-image
          libxcb-keysyms
          libxcb-render-util
          libxcb-util
          zstd
          brotli
          krb5

          # CUDA
          cudatoolkit
          cudaPackages.cuda_cudart

          # Build singularity/apptainer containers to share envs
          apptainer
        ])
        ++ buildPkgs # Include the build libraries
        ++ (map (p: p.dev) buildPkgs); # Include the development headers
      runScript = "fish";
      profile = ''
        # No MPLBACKEND: matplotlib picks Qt or GTK if the venv has their bindings, otherwise
        # Tk, which uv's python ships with
        # PyGObject finds typelibs from its own glib prefix, not from the FHS /usr/lib
        export GI_TYPELIB_PATH=/usr/lib/girepository-1.0
        # Image loaders including SVG, for the matplotlib window icon
        export GDK_PIXBUF_MODULE_FILE="${pkgs.librsvg.out}/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
        export CUDA_HOME="${pkgs.cudatoolkit}"
        export TORCH_CUDA_ARCH_LIST="8.6" # Compute capability of RTX 3050
        export SSL_CERT_FILE="${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
      '';
    }).env;
}
