"use client";

import { useState } from "react";
import { Page } from "@/components/gulsera/Shell";
import { Button, Field } from "@/components/gulsera/ui";
import { api } from "@/lib/gulsera/api";

const FIELDS = [["name", "Your name", "text"], ["shop_name", "Shop name", "text"], ["city", "City", "text"], ["phone", "Phone", "tel"], ["email", "Email", "email"], ["password", "Password (8 characters or more)", "password"]] as const;

export default function SellerForm() {
  const [f, setF] = useState<Record<string, string>>({});
  const [msg, setMsg] = useState("");
  const [done, setDone] = useState(false);
  return (
    <Page search={false}>
      <div className="mx-auto max-w-md px-4 py-6">
        <h1 className="text-[26px] font-semibold">Open your shop</h1>
        {done ? <p role="status" className="mt-4">{msg}</p> : (
          <form className="mt-5 space-y-4" onSubmit={async (e) => {
            e.preventDefault();
            try { setMsg((await api("/sellers/apply", "POST", f)).message); setDone(true); }
            catch (x) { setMsg(x instanceof Error ? x.message : "Please try again."); }
          }}>
            {FIELDS.map(([k, label, type]) => <Field key={k} label={label} type={type} required value={f[k] ?? ""} onChange={(e) => setF({ ...f, [k]: e.target.value })} />)}
            {msg && <p role="alert" className="text-[13px] text-red-700">{msg}</p>}
            <Button type="submit" className="w-full">Send application</Button>
          </form>
        )}
      </div>
    </Page>
  );
}
