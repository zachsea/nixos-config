{ pkgs, ... }:

let
  mediamtxConfig = pkgs.writeText "mediamtx.yml" ''
    rtsp: false
    rtmp: true
    hls: false
    webrtc: false
    srt: false
    moq: false

    paths:
      all_others:
        source: publisher
  '';

  retryScript = pkgs.writeText "vmstream.lua" ''
    local options = { url = "" }
    require("mp.options").read_options(options, "vmstream")

    local function load_stream()
        mp.commandv("loadfile", options.url, "replace")
    end

    mp.register_event("end-file", function(event)
        if event.reason == "error" or event.reason == "eof" then
            mp.add_timeout(2, load_stream)
        end
    end)

    mp.add_timeout(0, load_stream)
  '';

  vmstream = pkgs.writeShellApplication {
    name = "vmstream";

    runtimeInputs = with pkgs; [
      coreutils
      gnugrep
      pipewire
      mpv
      mediamtx
    ];

    text = ''
      url="''${1:-rtmp://127.0.0.1:1935/live/stream}"

      sink_ready() {
        pw-link --input | grep '^void:' >/dev/null
      }

      if sink_ready; then
        echo "vmstream: void sink already exists" >&2
        exit 1
      fi

      mediamtx "${mediamtxConfig}" &
      server=$!

      pw-loopback -m '[ FL FR ]' \
        --capture-props='media.class=Audio/Sink node.name=void node.description=Void' \
        --playback-props='node.name=void-out node.autoconnect=false' &
      loopback=$!

      cleanup() {
        kill "$loopback" "$server" 2>/dev/null || true
        wait "$loopback" "$server" 2>/dev/null || true
      }
      trap cleanup EXIT

      for _ in $(seq 50); do
        sink_ready && break
        sleep 0.1
      done

      sink_ready || {
        echo "vmstream: void sink did not appear" >&2
        exit 1
      }

      mpv --idle=yes \
          --force-window=immediate \
          --no-resume-playback \
          --demuxer-lavf-probe-info=yes \
          --demuxer-lavf-analyzeduration=5 \
          --demuxer-lavf-probesize=10M \
          --audio-device=pipewire/void \
          --audio-client-name=vmstream \
          --script="${retryScript}" \
          --script-opts="vmstream-url=$url"
    '';
  };

in
{
  home.packages = [ vmstream ];
}
