{
  self,
  lib,
  ...
}: {
  debug = true;

  nixos = {config, ...}: {
    options.cli.helix.enable = lib.mkEnableOption "Helix";

    config = lib.mkIf config.cli.helix.enable {
      wrappers.helix.enable = true;
      environment.variables.EDITOR = "hx";
      core.impermanence.hm.directories = [".local/share/codebook/cache"];
    };
  };

  theme."helix.toml".source = theme: pkgs:
    (pkgs.formats.toml {}).generate "helix.toml" (self.wrappers.helix.settings // {theme = theme.helix;});

  flake.wrappers.themed-helix = {
    imports = [self.wrapperModules.helix];
    flags."--config" = "/home/noah/.theme-config/helix.toml";
    settings = lib.mkForce {};
  };

  flake.wrappers.helix = {
    config,
    pkgs,
    ...
  }: {
    imports = [lib.w.wrapperModules.helix];

    runtimePkgs = [pkgs.nixd];

    settings = {
      theme = lib.themes.default.helix;

      editor = {
        scrolloff = 9;
        mouse = false;
        shell = ["nu" "-c"];
        line-number = "relative";
        completion-timeout = 5;
        completion-trigger-len = 1;
        color-modes = true;
        trim-final-newlines = true;
        trim-trailing-whitespace = true;
        end-of-line-diagnostics = "hint";
        statusline = {
          left = ["mode" "file-name" "read-only-indicator" "file-modification-indicator" "spacer" "spinner"];
          right = ["diagnostics" "workspace-diagnostics" "selections" "register" "position" "position-percentage" "file-encoding"];
          mode = {
            normal = "NORMAL";
            insert = "INSERT";
            select = "SELECT";
          };
          diagnostics = ["hint" "info" "warning" "error"];
          workspace-diagnostics = ["hint" "info" "warning" "error"];
        };
        lsp = {
          display-progress-messages = true;
          display-inlay-hints = true;
          goto-reference-include-declaration = false;
        };
        cursor-shape.insert = "bar";
        file-picker.hidden = false;
        whitespace.render = {
          nbsp = "all";
          nnbsp = "all";
          tab = "all";
        };
        whitespace.characters.tabpad = "·";
        soft-wrap.enable = true;
        smart-tab.supersede-menu = true;
        inline-diagnostics.cursor-line = "warning";
      };

      keys = {
        normal = {
          tab = "move_parent_node_end";
          S-tab = "move_parent_node_start";

          H = "extend_char_left";
          J = "extend_visual_line_down";
          K = "extend_visual_line_up";
          L = "extend_char_right";
          A-h = "goto_first_nonwhitespace";
          A-l = "goto_line_end";
          A-H = "extend_to_first_nonwhitespace";
          A-L = "extend_to_line_end";
          w = "move_next_sub_word_start";
          b = "move_prev_sub_word_start";
          e = "move_next_sub_word_end";
          W = "extend_next_sub_word_start";
          B = "extend_prev_sub_word_start";
          E = "extend_next_sub_word_end";
          A-w = "move_next_long_word_start";
          A-b = "move_prev_long_word_start";
          A-e = "move_next_long_word_end";
          A-W = "extend_next_long_word_start";
          A-B = "extend_prev_long_word_start";
          A-E = "extend_next_long_word_end";
          T = "extend_till_char";
          F = "extend_next_char";
          A-t = "till_prev_char";
          A-f = "find_prev_char";
          A-T = "extend_till_prev_char";
          A-F = "extend_prev_char";
          x = "select_line_below";
          X = "select_line_above";
          M = "@vmm<esc>";
          C-U = "@v<C-u><esc>";
          C-D = "@v<C-d><esc>";

          A-n = "extend_search_next";
          A-N = "extend_search_prev";
          A-j = "join_selections";
          A-J = "join_selections_space";

          C-r = ":reflow";

          C-p = '':lsp-workspace-command tinymist.pinMain "%sh{'%{buffer_name}' | path expand}"'';
          space.o = '':lsp-workspace-command tinymist.doStartBrowsingPreview ["--invert-colors=auto"]'';
        };

        insert.S-tab = "move_parent_node_start";
        insert.A-tab = "insert_tab";

        select = {
          tab = "extend_parent_node_end";
          S-tab = "extend_parent_node_start";

          H = "extend_char_left";
          J = "extend_visual_line_down";
          K = "extend_visual_line_up";
          L = "extend_char_right";
          A-h = "extend_to_first_nonwhitespace";
          A-l = "extend_to_line_end";
          A-H = "extend_to_first_nonwhitespace";
          A-L = "extend_to_line_end";
          w = "extend_next_sub_word_start";
          b = "extend_prev_sub_word_start";
          e = "extend_next_sub_word_end";
          W = "extend_next_sub_word_start";
          B = "extend_prev_sub_word_start";
          E = "extend_next_sub_word_end";
          A-w = "extend_next_long_word_start";
          A-b = "extend_prev_long_word_start";
          A-e = "extend_next_long_word_end";
          A-W = "extend_next_long_word_start";
          A-B = "extend_prev_long_word_start";
          A-E = "extend_next_long_word_end";
          T = "extend_till_char";
          F = "extend_next_char";
          A-t = "extend_till_prev_char";
          A-f = "extend_prev_char";
          A-T = "extend_till_prev_char";
          A-F = "extend_prev_char";
          x = "select_line_below";
          X = "select_line_above";
          M = "match_brackets";
          C-U = "page_cursor_half_up";
          C-D = "page_cursor_half_down";

          A-n = "extend_search_next";
          A-N = "extend_search_prev";
          A-j = "join_selections";
          A-J = "join_selections_space";
        };
      };
    };

    languages.language = lib.mapAttrsToList (name: value: {inherit name;} // value) (lib.recursiveUpdate
      (lib.genAttrs (map (x: x.name) (lib.importTOML "${pkgs.helix-unwrapped.src}/languages.toml").language) (_: {
        formatter.command = "treefmt";
        formatter.args = ["--stdin" "%{buffer_name}"];
        auto-format = true;
      }))
      {
        dart.language-servers = ["dart" "codebook"];
        git-commit.language-servers = ["codebook"];
        java.language-servers = ["jdtls" "codebook"];
        jjdescription.language-servers = ["codebook"];
        markdown.language-servers = ["codebook"];
        nix.language-servers = ["nixd" "codebook"];
        nu.file-types = ["nu"];
        nu.language-servers = ["nu-lsp" "codebook"];
        nuon = {
          scope = "source.nuon";
          file-types = ["nuon"];
          comment-token = "#";
          indent.tab-width = 2;
          indent.unit = "  ";
          language-servers = ["nu-lsp"];
          grammar = "nu";
        };
        qml.language-servers = ["qmlls" "codebook"];
        rust.language-servers = ["rust-analyzer" "codebook"];
        rust.rulers = [81];
        sql.language-servers = ["codebook"];
        typst.language-servers = ["tinymist" "codebook"];
        verilog.language-servers = ["verible-verilog-ls"];
      });

    constructFiles = lib.flip lib.mapAttrs' (lib.readDir "${pkgs.helix-unwrapped.src}/runtime/queries/nu") (x: _:
      lib.nameValuePair (lib.toCamelCase "nuon-queries-${lib.removeSuffix ".scm" x}") {
        relPath = "${config.binName}-config/helix/runtime/queries/nuon/${x}";
        output = config.generatedConfig.output;
        content = lib.readFile "${pkgs.helix-unwrapped.src}/runtime/queries/nu/${x}";
      });

    languages.language-server = {
      codebook = {
        command = lib.getExe pkgs.codebook;
        args = ["serve"];
        config.globalConfigPath = (pkgs.formats.toml {}).generate "codebook.toml" {
          dictionaries = ["en_us" "en_gb" "de"];
          ignore_paths = ["/nix/store/**" "/home/noah/.cargo/**"];
        };
      };

      nixd.config.nixd.options = {
        flake-parts.expr = "(builtins.getFlake \"/etc/nixos\").debug.options";
        flake-parts-per-system.expr = "(builtins.getFlake \"/etc/nixos\").currentSystem.options";
        wrappers.expr = "let lib = (builtins.getFlake \"/etc/nixos\").lib; in (lib.w.evalModule {imports = [lib.w.modules.default];}).options";
        nixos.expr = "(builtins.getFlake \"/etc/nixos\").nixosConfigurations.primary.options";
        home-manager.expr = "(builtins.getFlake \"/etc/nixos\").nixosConfigurations.primary.options.home-manager.users.type.getSubOptions []";
      };

      rust-analyzer.config = {
        assist.preferSelf = true;
        check.command = "clippy";
        completion.hideDeprecated = true;
        gotoImplementations.filterAdjacentDerives = true;
        hover.show.traitAssocItems = 5;
        references.excludeImports = true;
        references.excludeTests = true;
      };

      tinymist.config.tinymist.completion.symbol = "stepless";
      tinymist.config.tinymist.lint.enabled = true;

      verible-verilog-ls.command = "verible-verilog-ls";
      verible-verilog-ls.args = ["--rules_config_search"];
    };
  };
}
