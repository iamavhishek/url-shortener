import type { Access } from "../../types.ts";
import type { Choice } from "../kit/Choices.tsx";

export const accesses: readonly Choice<Access>[] = [
  {
    value: "read_create",
    label: "Read and create",
    text: "Make links and read their clicks, but delete nothing.",
  },
  {
    value: "read",
    label: "Read only",
    text: "See links and reports, without changing anything.",
  },
  {
    value: "create",
    label: "Create only",
    text: "Make new links, without seeing the ones you have.",
  },
  {
    value: "full",
    label: "Full access",
    text: "Everything above, and delete links with their clicks.",
  },
];

export const accessName = (access: Access): string =>
  accesses.find((item) => item.value === access)?.label ?? access;
