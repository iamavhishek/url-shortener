import { useState } from "react";
import { ChartNoAxesColumn, ExternalLink, Tag, Trash2 } from "lucide-react";
import { remove } from "../state/links.ts";
import Confirm from "./Confirm.tsx";
import Menu from "./Menu.tsx";

type LinkMenuProps = {
  code: string;
  /** A blocked link stays, or its name could be used again. */
  blocked: boolean;
  tag: () => void;
  /** Left out where the analytics are already on screen. */
  inspect?: () => void;
  onDeleted?: () => void;
  bordered?: boolean;
};

/** The same actions wherever a link appears. */
export default function LinkMenu({
  code,
  blocked,
  tag,
  inspect,
  onDeleted,
  bordered,
}: LinkMenuProps) {
  const [deleting, setDeleting] = useState(false);
  return (
    <>
      <Menu
        label="More actions"
        bordered={bordered}
        items={[
          ...(inspect
            ? [
                {
                  label: "View analytics",
                  icon: ChartNoAxesColumn,
                  onSelect: inspect,
                },
              ]
            : []),
          {
            label: "Open short link",
            icon: ExternalLink,
            onSelect: () =>
              window.open("/" + code, "_blank", "noopener,noreferrer"),
          },
          { label: "Tag campaign", icon: Tag, onSelect: tag },
          ...(blocked
            ? []
            : [
                {
                  label: "Delete link",
                  icon: Trash2,
                  onSelect: () => setDeleting(true),
                  destructive: true,
                },
              ]),
        ]}
      />
      {deleting && (
        <Confirm
          title="Delete this link?"
          action="Delete link"
          onConfirm={async () => {
            await remove(code);
            onDeleted?.();
          }}
          close={() => setDeleting(false)}
        >
          <b>/{code}</b> will stop working everywhere it’s shared, and its
          click history will be deleted.
        </Confirm>
      )}
    </>
  );
}
