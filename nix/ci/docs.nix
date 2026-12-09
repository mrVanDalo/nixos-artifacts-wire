# Antora documentation: build, serve and watch
_: {
  perSystem =
    {
      pkgs,
      lib,
      inputs',
      ...
    }:
    let
      mermaidExtension = inputs'.antora-flake.packages.antora-mermaid-extension;

      buildDocs = pkgs.writeShellApplication {
        name = "build-docs";
        runtimeInputs = [ pkgs.antora ];
        text = ''
          export ANTORA_CACHE_DIR="$PWD/.cache"
          export NODE_PATH="${mermaidExtension}/lib/node_modules"
          echo "Building documentation..."
          cd docs
          antora \
            --stacktrace \
            --extension @sntke/antora-mermaid-extension \
            --to-dir ../build/site \
            antora-playbook.yml
          echo
          echo "Site generated in: build/site"
        '';
      };

      serveDocs = pkgs.writeShellApplication {
        name = "serve-docs";
        runtimeInputs = [ pkgs.python3 ];
        text = ''
          ${lib.getExe buildDocs}

          echo "Starting local server at http://localhost:8000"
          echo "Press Ctrl+C to stop"
          cd build/site
          python3 -m http.server 8000
        '';
      };

      watchDocs = pkgs.writeShellApplication {
        name = "watch-docs";
        runtimeInputs = [ pkgs.watchexec ];
        text = ''
          echo "Watching docs/ for changes..."
          echo "Press Ctrl+C to stop"
          watchexec \
            --watch docs \
            --exts adoc,yml,yaml \
            ${lib.getExe buildDocs}
        '';
      };

      mkApp = application: {
        type = "app";
        program = lib.getExe application;
      };
    in
    {
      apps = {
        build-docs = mkApp buildDocs;
        serve-docs = mkApp serveDocs;
        watch-docs = mkApp watchDocs;
      };
    };
}
