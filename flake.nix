{
  description = "bend-time: Gregorian dates (any year from 0) and ISO 8601 times in Bend (time)";

  inputs = {
    # the pinned Bend (2.0.39, with BendTT for --verdict), as mugen-app's
    bend-frp.url = "github:hhefesto/bend-frp";
    nixpkgs.follows = "bend-frp/nixpkgs";
  };

  outputs = inputs@{ self, nixpkgs, bend-frp, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      lib = pkgs.lib;
      bend = bend-frp.packages.${system}.bend;
      # the libraries this one imports (../bend-NAME/), put beside it
      deps = [  ];
      modules = [ "Time" ];
      # what the hub's package holds beside hub/Package.bend and the LICENSE
      hubFiles = modules;
      # modules over foreign (C) effects: the check names those defs, and
      # nothing else may fail
      foreign = [ ];
      # run `script` in a writable copy of the source, its libraries beside it
      inSource = name: tools: script:
        pkgs.runCommand "bend-time-${name}" { nativeBuildInputs = [ bend ] ++ tools; } ''
          export HOME=$TMPDIR BEND_NO_TELEMETRY=1
          mkdir w
          cp -r ${self} w/bend-time
          ${lib.concatMapStrings (x: "cp -r ${inputs."bend-${x}"} w/bend-${x}\n") deps}
          chmod -R u+w w
          cd w/bend-time
          ${script}
          touch $out
        '';
    in {
      # the source, to put beside a Bend program as bend-time/
      packages.${system} = {
      default = pkgs.runCommand "bend-time" { } ''
        cp -r ${self} $out
        chmod u+w $out
        rm -f $out/flake.nix $out/flake.lock
      '';
      # the package for the Bend hub, as `bend Package.bend --publish
      # hhefesto-time@VERSION` takes it: hub/Package.bend (it imports the
      # module) beside the module and the LICENSE
      hub = pkgs.runCommand "bend-time-hub" { } ''
        mkdir $out
        cp ${self}/hub/Package.bend ${self}/LICENSE $out/
        cp ${lib.concatMapStringsSep " " (f: "${self}/${f}.bend") hubFiles} $out/
      '';
      };

      checks.${system} = {
        # the hub's package checks as it will be published, alone (an empty
        # BEND_LIB): its entry and all it imports, under --verdict; and it
        # holds those files and no others
        hub = pkgs.runCommand "bend-time-hub-check" { nativeBuildInputs = [ bend ]; } ''
          export HOME=$TMPDIR BEND_NO_TELEMETRY=1 BEND_LIB=$TMPDIR/lib
          mkdir $BEND_LIB
          cp -r ${self.packages.${system}.hub} w
          chmod -R u+w w
          cd w
          bend Package.bend --verdict 2>&1 | tee ../log
          grep -qx 'ALL PROOFS CHECK' ../log
          find . -type f | sort | tee ../files
          test "$(wc -l < ../files)" = ${toString (2 + builtins.length hubFiles)}
          cp ../log $out
        '';
        # dates before 1970 and after: every day from 0000-03-01 to 2400-12-31,
        # there and back; the chat's times (probe/, compiled: clang)
        dates = inSource "dates" [ pkgs.clang ] ''
          bend probe/Dates.bend -o dates
          ./dates | tee out
          grep -qx 'dates ok' out
        '';
        times = inSource "times" [ pkgs.clang ] ''
          bend probe/Time.bend -o times
          ./times | tee out
          grep -qx 'time ok' out
        '';
        # aeson 2.2's UTCTime (text-iso8601): 79 times, as the Haskell backend
        # read them or the words it refused them with (probe/Zoned.bend)
        zoned = inSource "zoned" [ ] ''
          bend probe/Zoned.bend | tee out
          grep -qx 'zoned ok' out
        '';
        modules = inSource "modules" [ ] (lib.concatMapStrings (m: ''
          echo "== ${m}"
          bend ${m}.bend --check-only 2>&1 | tee m.log
          grep -q 'ALL PROOFS CHECK' m.log
        '') modules + lib.concatMapStrings (m: ''
          echo "== ${m} (foreign effects)"
          bend ${m}.bend --check-only 2>&1 | tee m.log || true
          grep -q '^defs that depend on foreign effects: ' m.log
          ! grep -v -e '^SOME PROOFS FAIL$' -e '^Error: [0-9]* defs\? rel[a-z]* on unsafe or foreign code:$' \
            -e '^defs that depend on foreign effects: ' m.log
        '') foreign);
      };
    };
}
