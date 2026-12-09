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
    document.querySelector("ul[data-js='messages-pub-sub']").insertAdjacentHTML("beforeend", data[0]);
  }
};
