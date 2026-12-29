import { Page } from "@/components/gulsera/Shell";

export const metadata = { title: "About Gulsera" };

export default function Info() {
  return (
    <Page search={false}>
      <div className="mx-auto max-w-xl px-4 py-6">
        <h1 className="text-[26px] font-semibold">About Gulsera</h1>
        <p className="mt-3 text-[15px]">Gulsera is a marketplace for women’s fashion from independent boutiques and brands. You shop from several stores in one bag, and each shop delivers its own items.</p>
      </div>
    </Page>
  );
}
