import { Page } from "@/components/gulsera/Shell";

export const metadata = { title: "Contact us" };

export default function Info() {
  return (
    <Page search={false}>
      <div className="mx-auto max-w-xl px-4 py-6">
        <h1 className="text-[26px] font-semibold">Contact us</h1>
        <p className="mt-3 text-[15px]">Email <a className="underline" href="mailto:support@gulsera.example">support@gulsera.example</a>. Signed-in buyers can also open a support ticket from the buyer dashboard.</p>
      </div>
    </Page>
  );
}
