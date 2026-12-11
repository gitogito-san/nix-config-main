_:

{
  programs.fish = {
    enable = true;

    shellAbbrs = {
      del = "clear";
      nos = "nh os switch ~/nix-config";
      nob = "nh os boot ~/nix-config";
      update-local = "git -C ~/nix-config pull && nh os switch";
      deploy-server = "deploy .#trigkey";
      ssh-sol = "autossh -M 0 sol";
      ssh-ced = "autossh -M 0 ced";
      wake-pc = "wakeonlan FC:9D:05:30:D3:C6";
      qlcplus5 = "env QT_STYLE_OVERRIDE=Fusion qlcplus5";
    };

    functions = {
      ytdl = ''
        yt-dlp \
          -f "140/ba/b" \
          --extract-audio \
          --audio-format m4a \
          --embed-thumbnail \
          --convert-thumbnails jpg \
          --ppa "ThumbnailsConvertor:-qmin 1 -q:v 1 -vf crop=\"'if(gt(ih,iw),iw,ih)':'if(gt(iw,ih),ih,iw)'\",scale=\"'min(500,iw)':'min(500,ih)'\"" \
          --embed-metadata \
          --replace-in-metadata "title" "(?i)\s*[\[\(【](?:official\s*(?:music\s*)?(?:video|audio|mv|lyric\s*video)?|music\s*video|mv|lyric\s*video|visualizer|公式(?:mv|動画)?|full\s*ver\.?)[\]\)】]" "" \
          --replace-in-metadata "title" "^\s+|\s+\$" "" \
          --parse-metadata "%(title)s:%(meta_title)s" \
          --parse-metadata "%(artists,artist,creators,uploader,channel,creator|)l:^(?P<uploader>.*?)(?:(?= - Topic)|\$)" \
          --parse-metadata "%(uploader)s:%(artist)s" \
          --parse-metadata "%(artist|)s:^(?P<first_artist>.*?)(?:(?=,\s+)|\$)" \
          --parse-metadata "%(album,playlist_title,playlist|)s:%(meta_album)s" \
          --parse-metadata "%(album_artist,first_artist|)s:%(album_artist)s" \
          --parse-metadata "%(release_year,release_date>%Y,upload_date>%Y)s:(?P<meta_date>\d+)" \
          --parse-metadata "%(playlist_index|)s:%(track_number)s" \
          --trim-filenames 177 \
          --output "%(uploader)s - %(title)s.%(ext)s" \
          $argv
      '';
    };
    interactiveShellInit = ''
      if test -f /run/agenix/copilotApiKey
        set -gx COPILOT_API_KEY (cat /run/agenix/copilotApiKey)
      end

      if test -f /run/agenix/geminiApiKey
        set -gx GEMINI_API_KEY (cat /run/agenix/geminiApiKey)
      end

      set -g fish_greeting ""
    '';
  };
}
