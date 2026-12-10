import { redirect } from "next/navigation";

// Old Solamo page: Gulsera uses /explore.
export default function Page() {
  redirect("/explore");
}
