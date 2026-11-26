export default {
  id: "dotfiles.terminal-title",
  setup({ renderer }) {
    // OpenCode has no title-format setting; preserve its title updates without the prefix.
    const original = renderer.setTerminalTitle;
    const setTerminalTitle = function (title) {
      return original.call(this, title.replace(/^OC \| /, ""));
    };
    renderer.setTerminalTitle = setTerminalTitle;

    return () => {
      if (renderer.setTerminalTitle === setTerminalTitle) {
        renderer.setTerminalTitle = original;
      }
    };
  },
};
