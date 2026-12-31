// What renderfarm tells an application, and what it can ask. An application is walled off, so this is all it has of renderfarm.
export type Renderfarm = {
  workspace: string;
  /** who's looking */
  person: string;
  dark: boolean;
  spaces: { name: string; title: string; projects: { name: string; title: string }[] }[];
};
const inside = parent !== window;
/** Told at once, and again whenever something in the workspace changes. Opened by itself, it's told of a made-up one. */
export function renderfarm(told: (is: Renderfarm) => void) {
  const say = (is: Renderfarm) => {
    document.documentElement.classList.toggle("dark", is.dark);
    told(is);
  };
  if (!inside)
    return say({
      workspace: "Oak Studio",
      person: "Ann",
      dark: matchMedia("(prefers-color-scheme: dark)").matches,
      spaces: [
        {
          name: "cedar",
          title: "Cedar",
          projects: [
            { name: "spring", title: "Spring" },
            { name: "summer", title: "Summer" },
          ],
        },
      ],
    });
  addEventListener("message", (e) => {
    if (e.source === parent && e.data?.renderfarm) say(e.data.renderfarm);
  });
  parent.postMessage({ renderfarm: "ready" }, "*");
}
/** Goes to a space in renderfarm, or a project in it. */
export const open = (space: string, project?: string) =>
  parent.postMessage({ renderfarm: "open", space, project }, "*");
