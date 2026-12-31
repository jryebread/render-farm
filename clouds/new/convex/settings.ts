// Pages of your own in renderfarm's Settings. You say what's there, and renderfarm draws it.
import { settings } from "@renderfarm/clouds/part";
import type { DataModel } from "./_generated/dataModel.js";

export const { read, set } = settings<DataModel>({});
