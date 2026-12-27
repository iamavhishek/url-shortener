import { useRef } from "react";
import { createPortal } from "react-dom";
import { Download } from "lucide-react";
import { QRCodeCanvas, QRCodeSVG } from "qrcode.react";
import Button from "./kit/Button.tsx";
import Modal from "./Modal.tsx";

type QrDialogProps = {
  code: string;
  url: string;
  close: () => void;
};

function save(href: string, name: string) {
  const link = document.createElement("a");
  link.href = href;
  link.download = name;
  link.click();
}

export default function QrDialog({ code, url, close }: QrDialogProps) {
  const svg = useRef<SVGSVGElement>(null);
  const canvas = useRef<HTMLCanvasElement>(null);
  const local = ["localhost", "127.0.0.1", "[::1]"].includes(location.hostname);
  function savePng() {
    if (canvas.current)
      save(canvas.current.toDataURL("image/png"), `snip-${code}.png`);
  }
  function saveSvg() {
    if (!svg.current) return;
    const text = new XMLSerializer().serializeToString(svg.current);
    const href = URL.createObjectURL(
      new Blob([text], { type: "image/svg+xml" }),
    );
    save(href, `snip-${code}.svg`);
    setTimeout(() => URL.revokeObjectURL(href), 1000);
  }
  // The body keeps link row styles away from the dialog.
  return createPortal(
    <Modal title="QR code" close={close}>
      <div className="qr">
        <QRCodeSVG
          ref={svg}
          value={url}
          size={240}
          level="M"
          marginSize={4}
          title={"QR code for " + url}
        />
        <QRCodeCanvas
          ref={canvas}
          value={url}
          size={1024}
          level="M"
          marginSize={4}
          hidden
        />
        <p className="qr-url">{url}</p>
        {local && (
          <p className="dialog-note">
            This address only works on this computer, so a phone can scan the
            code but can’t open the link.
          </p>
        )}
        <div className="qr-actions">
          <Button variant="primary" icon={Download} onClick={savePng}>
            Download PNG
          </Button>
          <Button icon={Download} onClick={saveSvg}>
            Download SVG
          </Button>
        </div>
      </div>
    </Modal>,
    document.body,
  );
}
