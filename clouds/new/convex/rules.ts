// What has to be so before renderfarm posts, emails or delivers anything of this client's.
import { rules } from "@renderfarm/clouds/part";
import type { DataModel } from "./_generated/dataModel.js";

export const { before } = rules<DataModel>({});
