import { Suspense } from "react";
import { Account } from "@/components/gulsera/Pages";

export const metadata = { title: "Account", robots: { index: false } };

export default function Page() {
  return (
    <Suspense>
      <Account />
    </Suspense>
  );
}
