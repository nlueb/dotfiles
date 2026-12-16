{
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    historyWidget.zsh.command = "";

    defaultOptions = [
      "--color=dark"
      "--info=inline"
      "--prompt='󱎸 '"
      "--pointer="
      "--marker="
    ];

    colors = {
      fg = "#3a404b";
      bg = "-1";
      hl = "#8a92a3";
      "fg+" = "#B4BCCB";
      "bg+" = "-1";
      "hl+" = "#B267E6";
      info = "#5c6370";
      prompt = "#B267E6";
      pointer = "#FFCC00";
      marker = "#E0C285";
      spinner = "#B267E6";
    };
  };
}
