import { requireUser } from "@/lib/authz";
import { KundeForm } from "@/components/KundeForm";
import { kundeAnlegen } from "../actions";

export default async function NeuerKundePage() {
  await requireUser();
  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-bold text-brand-dark">Neue:r Kund:in</h1>
      <KundeForm action={kundeAnlegen} />
    </div>
  );
}
