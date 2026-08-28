"use client";

import { useRef, useState } from "react";
import SignatureCanvas from "react-signature-canvas";

/**
 * Digitale Unterschrift zur Bestätigung des Besuchs/der Stunden durch die
 * Kundin/den Kunden. Schreibt das Ergebnis als Data-URL (PNG) in ein
 * verstecktes Formularfeld, damit es mit dem restlichen Formular gesendet wird.
 */
export function SignaturePad({
  fieldName = "unterschriftBild",
}: {
  fieldName?: string;
}) {
  const padRef = useRef<SignatureCanvas>(null);
  const [dataUrl, setDataUrl] = useState<string>("");
  const [isEmpty, setIsEmpty] = useState(true);

  function uebernehmen() {
    const pad = padRef.current;
    if (!pad || pad.isEmpty()) {
      setDataUrl("");
      setIsEmpty(true);
      return;
    }
    setDataUrl(pad.getTrimmedCanvas().toDataURL("image/png"));
    setIsEmpty(false);
  }

  function loeschen() {
    padRef.current?.clear();
    setDataUrl("");
    setIsEmpty(true);
  }

  return (
    <div className="signature-pad">
      <div className="border border-black/20 rounded-md bg-white overflow-hidden">
        <SignatureCanvas
          ref={padRef}
          penColor="#1c2521"
          canvasProps={{
            className: "w-full h-40 touch-none",
          }}
          onEnd={uebernehmen}
        />
      </div>
      <div className="flex items-center justify-between mt-2">
        <p className="text-xs text-foreground/50">
          {isEmpty
            ? "Bitte hier mit dem Finger/Stift unterschreiben lassen."
            : "✓ Unterschrift erfasst."}
        </p>
        <button
          type="button"
          onClick={loeschen}
          className="text-xs text-brand-dark underline"
        >
          Löschen &amp; neu
        </button>
      </div>
      <input type="hidden" name={fieldName} value={dataUrl} />
    </div>
  );
}
