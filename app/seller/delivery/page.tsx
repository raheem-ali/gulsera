import { redirect } from "next/navigation";
import { DASHBOARD_URL } from "@/lib/gulsera/api";

// Sellers edit delivery charges in the dashboard.
export default function Page() {
  redirect(`${DASHBOARD_URL}/seller/delivery`);
}
