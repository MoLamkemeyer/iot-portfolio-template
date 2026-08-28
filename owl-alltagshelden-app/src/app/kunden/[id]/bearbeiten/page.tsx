import { notFound } from "next/navigation";
import { requireUser } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { KundeForm } from "@/components/KundeForm";
import { kundeAktualisieren } from "../../actions";

export default async function KundeBearbeitenPage({
  params,
}: PageProps<"/kunden/[id]/bearbeiten">) {
  const { id } = await params;
  const user = await requireUser();

  const kunde = await prisma.kunde.findUnique({
    where: { id },
    include: { zustaendige: { select: { id: true } } },
  });
  if (!kunde) notFound();

  const darfBearbeiten =
    user.role === "GRUENDER" || kunde.zustaendige.some((m) => m.id === user.id);
  if (!darfBearbeiten) notFound();

  async function action(formData: FormData) {
    "use server";
    await kundeAktualisieren(id, formData);
  }

  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-bold text-brand-dark">
        {kunde.vorname} {kunde.nachname} bearbeiten
      </h1>
      <KundeForm action={action} kunde={kunde} />
    </div>
  );
}
