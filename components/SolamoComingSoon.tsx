import React from "react";
import Link from "next/link";
import { ArrowRight, Clock, Mail } from "lucide-react";
import SolamoHeader from "@/components/SolamoHeader";
import SolamoFooter from "@/components/SolamoFooter";

type Props = {
  titleStart: string; // normal-colour part of the heading
  titleAccent: string; // green part of the heading
  description: string;
  Icon?: React.ComponentType<{ className?: string }>;
};

export default function SolamoComingSoon({
  titleStart,
  titleAccent,
  description,
  Icon = Clock,
}: Props) {
  return (
    <div className="min-h-screen flex flex-col bg-white text-[#1f2937]">
      <SolamoHeader />

      <main className="max-w-[1400px] mx-auto px-3 sm:px-5 lg:px-6 xl:px-8 py-10 flex-grow w-full">
        <div className="flex flex-col items-center justify-center py-16 sm:py-24 text-center bg-[#f9faf8] rounded-2xl border border-gray-200">
          <div className="w-16 h-16 rounded-full bg-[#f2f9e6] text-[#79B900] flex items-center justify-center mb-4">
            <Icon className="w-8 h-8" />
          </div>

          <span className="text-xs font-bold uppercase tracking-wide bg-[#f2f9e6] text-[#4D7C0F] px-3 py-1 rounded-full mb-4">
            Coming Soon
          </span>

          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 mb-2">
            {titleStart} <span className="text-[#4D7C0F]">{titleAccent}</span>
          </h1>

          <p className="text-gray-500 text-sm max-w-md mb-8 px-4">
            {description}
          </p>

          <div className="flex flex-col sm:flex-row items-center gap-3">
            <Link
              href="https://solamo.pk/"
              className="inline-flex items-center gap-2 bg-[#79B900] hover:bg-[#5f9200] text-white font-bold px-6 py-3 rounded-xl transition shadow-sm text-sm"
            >
              Back to Shop
              <ArrowRight className="w-4 h-4" />
            </Link>

            <a
              href="mailto:info@Solamoenergy.com"
              className="inline-flex items-center gap-2 bg-white hover:bg-gray-100 text-black font-bold px-6 py-3 rounded-xl border border-gray-200 transition text-sm"
            >
              <Mail className="w-4 h-4" />
              Contact Support
            </a>
          </div>
        </div>
      </main>

      <SolamoFooter />
    </div>
  );
}