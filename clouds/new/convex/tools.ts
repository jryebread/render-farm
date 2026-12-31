// What renderfarm's agents can do with this part, beside everything they can do already.
import { tools } from "@renderfarm/clouds/part";
import type { DataModel } from "./_generated/dataModel.js";

export const { list, asks, use } = tools<DataModel>({});
