export function getChannelName() {
  const messagesList = document.querySelector("ul[data-js='messages-pub-sub']");
  return { channel: "ClientChannel", id: messagesList.dataset.clientId }
}

export const callback = {
  connected() {
    console.log("We're connected!")
  },

  disconnected() {
    console.log("We're disconnected!")
  },

  received(data) {
    const newContent = data[0];
    const messagesList = document.querySelector("ul[data-js='messages-pub-sub']");
    const template = document.createElement("template");
    template.innerHTML = newContent;
    template.content.querySelectorAll("script").forEach(s => s.remove());
    messagesList.append(template.content);
  }
};
