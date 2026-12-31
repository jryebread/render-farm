import { renderfarm } from "@renderfarm/clouds/matrix";
import { httpRouter } from "convex/server";
import { components } from "./_generated/api.js";
import { env } from "./_generated/server.js";

const http = httpRouter();
renderfarm(http, components.matrix, () => env.RENDERFARM_KEY);
export default http;
