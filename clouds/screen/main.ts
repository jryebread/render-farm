import { open, renderfarm } from "./renderfarm.ts";

const app = document.querySelector("#app")!;
renderfarm((is) => {
  // somebody may be asked in to see this and have no projects of their own
  if (!is.spaces.length) return app.replaceChildren("Nothing is here yet.");
  app.replaceChildren(
    ...is.spaces.flatMap((s) => {
      const h = document.createElement("h2");
      h.textContent = s.title;
      return [
        h,
        ...s.projects.map((p) => {
          const b = document.createElement("button");
          b.className = "row";
          b.textContent = p.title;
          b.onclick = () => open(s.name, p.name);
          return b;
        }),
      ];
    }),
  );
});
