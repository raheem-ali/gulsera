'use client';

// Next.js App Router page. Save as: app/start/page.tsx  (URL: /start)
// Set NEXT_PUBLIC_META_PIXEL_ID in .env, or replace PIXEL_ID below.

import Script from 'next/script';
import { Poppins } from 'next/font/google';

const poppins = Poppins({ subsets: ['latin'], weight: ['500', '600', '700', '800'], display: 'swap' });

const PIXEL_ID = process.env.NEXT_PUBLIC_META_PIXEL_ID || 'YOUR_PIXEL_ID';
const SIGNUP_URL = 'https://seller.solamo.pk'; // change to the direct Sign Up link if there is one
const WHATSAPP_URL = 'https://wa.me/923141349717';

declare global {
  interface Window {
    fbq?: (...args: unknown[]) => void;
  }
}

const track = (name: string) => {
  if (typeof window !== 'undefined' && window.fbq) window.fbq('trackCustom', name);
};

const css = `
.sl *{box-sizing:border-box}
.sl{max-width:560px;margin:0 auto;padding-bottom:96px;overflow:hidden;background:#fff;color:#111}
.sl a{text-decoration:none}
.sl .pad{padding-left:18px;padding-right:18px}
.sl .top{display:flex;align-items:center;justify-content:space-between;padding-top:16px}
.sl .logo1{font-weight:800;font-size:30px;letter-spacing:1px;color:#2f9a1f;line-height:1}
.sl .logo2{font-weight:600;font-size:11px;letter-spacing:6px;color:#0a3fa8;margin-top:2px}
.sl .wa{display:flex;align-items:center;gap:6px;min-height:44px;padding:0 14px;border-radius:22px;border:2px solid #167a2c;color:#167a2c;font-size:15px;font-weight:700}
.sl h1{margin:26px 0 0;font-size:44px;line-height:1.05;font-weight:800;letter-spacing:-1px}
.sl h1 span{display:block}
.sl .lead{margin:10px 0 0;font-size:19px;line-height:1.45;font-weight:500;color:#222}
.sl .chips{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px}
.sl .chips span{background:#e7f5e9;color:#0f5f21;font-size:14px;font-weight:700;padding:6px 12px;border-radius:16px}
.sl .hero-art{margin-top:8px}
.sl .btn{display:flex;align-items:center;justify-content:center;gap:12px;min-height:72px;border-radius:40px;background:#fdc82f;color:#111;font-size:24px;font-weight:700;box-shadow:0 5px 0 #d9a312}
.sl h2{margin:0 0 2px;font-size:28px;font-weight:800;line-height:1.15;color:#0a3fa8}
.sl .sec{padding-top:34px;display:flex;flex-direction:column;gap:14px}
.sl .card{display:flex;align-items:center;gap:16px;border:2px solid #dfe8e1;border-radius:18px;padding:14px}
.sl .ic{flex:0 0 60px;width:60px;height:60px;border-radius:30px;background:#167a2c;display:flex;align-items:center;justify-content:center}
.sl .card .t{font-size:20px;font-weight:600;line-height:1.3}
.sl .step{display:flex;align-items:center;gap:14px}
.sl .num{flex:0 0 48px;width:48px;height:48px;border-radius:24px;background:#0a3fa8;color:#fff;display:flex;align-items:center;justify-content:center;font-size:24px;font-weight:800}
.sl .step .t{font-size:19px;font-weight:600;line-height:1.3}
.sl .final{margin:36px 18px 0;border:3px solid #167a2c;border-radius:24px;padding:24px 18px;display:flex;flex-direction:column;gap:14px;text-align:center}
.sl .final h2{color:#167a2c;font-size:28px;line-height:1.2;margin:0}
.sl .final .btn{min-height:68px;font-size:23px}
.sl .wa2{display:flex;align-items:center;justify-content:center;gap:10px;min-height:54px;border-radius:30px;border:2px solid #167a2c;color:#167a2c;font-size:17px;font-weight:700}
.sl-bar{position:fixed;left:0;right:0;bottom:0;padding:10px 14px;background:#fff;border-top:1px solid #dfe8e1;display:flex;justify-content:center;z-index:50}
.sl-bar a{display:flex;align-items:center;justify-content:center;flex:1;max-width:532px;min-height:56px;border-radius:30px;background:#fdc82f;color:#111;font-size:20px;font-weight:700;text-decoration:none}
`;

const waIcon = (size: number) => (
  <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="#167a2c" strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M21 11.5a8.5 8.5 0 0 1-12.6 7.4L3 20.5l1.7-5.2A8.5 8.5 0 1 1 21 11.5z" />
  </svg>
);

const iconProps = {
  width: 32,
  height: 32,
  viewBox: '0 0 24 24',
  fill: 'none',
  stroke: '#fff',
  strokeWidth: 2.2,
  strokeLinecap: 'round' as const,
  strokeLinejoin: 'round' as const,
  'aria-hidden': true,
};

export default function StartPage() {
  return (
    <div className={poppins.className} style={{ background: '#fff', minHeight: '100vh' }}>
      <style dangerouslySetInnerHTML={{ __html: css }} />

      <Script id="meta-pixel" strategy="afterInteractive">
        {`!function(f,b,e,v,n,t,s){if(f.fbq)return;n=f.fbq=function(){n.callMethod?n.callMethod.apply(n,arguments):n.queue.push(arguments)};if(!f._fbq)f._fbq=n;n.push=n;n.loaded=!0;n.version='2.0';n.queue=[];t=b.createElement(e);t.async=!0;t.src=v;s=b.getElementsByTagName(e)[0];s.parentNode.insertBefore(t,s)}(window,document,'script','https://connect.facebook.net/en_US/fbevents.js');
fbq('init','${PIXEL_ID}');fbq('track','PageView');`}
      </Script>

      <div className="sl">
        <div className="top pad">
          <div>
            <div className="logo1">SOLAMO</div>
            <div className="logo2">ENERGY</div>
          </div>
          <a className="wa" href={WHATSAPP_URL} onClick={() => track('ClickWhatsApp')}>
            {waIcon(18)}
            <span>WhatsApp</span>
          </a>
        </div>

        <div className="pad">
          <h1>
            <span style={{ color: '#111' }}>Free Main</span>
            <span style={{ color: '#167a2c' }}>Apni Dukan</span>
            <span style={{ color: '#0a3fa8' }}>Online Karain</span>
          </h1>
          <p className="lead">Sirf 5 minute mein apni shop banayein aur naye customers payein.</p>
          <div className="chips">
            <span>100% FREE</span>
            <span>Registration charges nahi</span>
            <span>Commission nahi</span>
          </div>
        </div>

        <div className="hero-art">
          {/* To use a photo instead: <img src="/images/shopkeeper.jpg" alt="" style={{ width: '100%', height: 'auto', display: 'block' }} /> */}
          <svg viewBox="0 0 400 270" width="100%" height="270" preserveAspectRatio="xMidYMax meet" role="img" aria-label="Dukan aur mobile phone ka nishan" style={{ display: 'block' }}>
            <circle cx="200" cy="150" r="118" fill="#e7f5e9" />
            <circle cx="70" cy="60" r="20" fill="#fdc82f" />
            <g stroke="#fdc82f" strokeWidth="5" strokeLinecap="round">
              <path d="M70 22v10M70 88v10M32 60h10M98 60h10M43 33l7 7M97 87l7 7M43 87l7-7M97 33l7-7" />
            </g>
            <rect x="95" y="118" width="210" height="122" rx="6" fill="#fff" stroke="#0a3fa8" strokeWidth="5" />
            <path d="M85 118l14-52h202l14 52z" fill="#2f9a1f" stroke="#0a3fa8" strokeWidth="5" strokeLinejoin="round" />
            <path d="M120 66l-9 52M153 66l-5 52M186 66l-2 52M219 66l2 52M252 66l5 52M285 66l9 52" stroke="#fff" strokeWidth="12" />
            <path d="M85 118l14-52h202l14 52z" fill="none" stroke="#0a3fa8" strokeWidth="5" strokeLinejoin="round" />
            <path d="M85 118q17 22 34 0q17 22 34 0q17 22 34 0q17 22 34 0q17 22 34 0q17 22 34 0q17 22 34 0" fill="#2f9a1f" stroke="#0a3fa8" strokeWidth="5" />
            <rect x="115" y="160" width="76" height="80" rx="4" fill="#dcebff" stroke="#0a3fa8" strokeWidth="5" />
            <rect x="215" y="160" width="70" height="80" rx="4" fill="#0a3fa8" />
            <circle cx="271" cy="202" r="5" fill="#fff" />
            <rect x="124" y="214" width="22" height="20" rx="2" fill="#fdc82f" stroke="#0a3fa8" strokeWidth="3" />
            <rect x="152" y="206" width="28" height="28" rx="2" fill="#fff" stroke="#0a3fa8" strokeWidth="3" />
            <rect x="80" y="236" width="240" height="14" rx="4" fill="#0a3fa8" />
            <g transform="translate(300 110) rotate(8)">
              <rect x="0" y="0" width="74" height="132" rx="14" fill="#0a2a6b" />
              <rect x="6" y="14" width="62" height="100" rx="6" fill="#fff" />
              <rect x="12" y="20" width="50" height="8" rx="3" fill="#2f9a1f" />
              <rect x="12" y="34" width="22" height="22" rx="4" fill="#0a3fa8" />
              <rect x="40" y="34" width="22" height="22" rx="4" fill="#2f9a1f" />
              <rect x="12" y="62" width="22" height="22" rx="4" fill="#2f9a1f" />
              <rect x="40" y="62" width="22" height="22" rx="4" fill="#0a3fa8" />
              <rect x="12" y="92" width="50" height="14" rx="7" fill="#fdc82f" />
            </g>
            <g transform="translate(40 150) rotate(-8)">
              <path d="M24 0a24 24 0 0 1 24 24c0 18-24 44-24 44S0 42 0 24A24 24 0 0 1 24 0z" fill="#0a3fa8" stroke="#fff" strokeWidth="4" />
              <circle cx="24" cy="24" r="9" fill="#fff" />
            </g>
          </svg>
        </div>

        <div className="pad" style={{ paddingTop: 6 }}>
          <a className="btn" href={SIGNUP_URL} onClick={() => track('ClickRegister')}>
            <span>Dukan Register Karein</span>
            <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#111" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d="M5 12h14M13 6l6 6-6 6" />
            </svg>
          </a>
        </div>

        <div className="pad sec">
          <h2>Aap ko kya milega?</h2>
          <div className="card">
            <div className="ic">
              <svg {...iconProps}><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></svg>
            </div>
            <div className="t">Aap ki dukan 24 ghante online</div>
          </div>
          <div className="card">
            <div className="ic">
              <svg {...iconProps}><circle cx="9" cy="8" r="3.2" /><circle cx="17" cy="9" r="2.6" /><path d="M2.5 20c0-3.5 2.8-5.8 6.5-5.8s6.5 2.3 6.5 5.8" /><path d="M16 14.5c3 0 5.5 1.8 5.5 5" /></svg>
            </div>
            <div className="t">Apne area se bahar bhi customers</div>
          </div>
          <div className="card">
            <div className="ic">
              <svg {...iconProps}><path d="M3 12V4h8l10 10-8 8L3 12z" /><circle cx="7.5" cy="8.5" r="1.4" /></svg>
            </div>
            <div className="t">Apna saman, apni qeemat</div>
          </div>
          <div className="card">
            <div className="ic">
              <svg {...iconProps}><path d="M21 11.5a8.5 8.5 0 0 1-12.6 7.4L3 20.5l1.7-5.2A8.5 8.5 0 1 1 21 11.5z" /></svg>
            </div>
            <div className="t">Seedhi enquiry phone ya WhatsApp par</div>
          </div>
        </div>

        <div className="pad sec">
          <h2>Sirf 3 qadam</h2>
          <div className="step"><div className="num">1</div><div className="t">Peela button dabayein</div></div>
          <div className="step"><div className="num">2</div><div className="t">Dukan ka naam aur phone number likhein</div></div>
          <div className="step"><div className="num">3</div><div className="t">Apna saman lagayein, bas!</div></div>
        </div>

        <div className="final">
          <h2>Bilkul FREE! Aaj hi apni dukan register karein</h2>
          <a className="btn" href={SIGNUP_URL} onClick={() => track('ClickRegister')}>Dukan Register Karein</a>
          <a className="wa2" href={WHATSAPP_URL} onClick={() => track('ClickWhatsApp')}>
            {waIcon(22)}
            <span>Madad chahiye? +92 314 1349717</span>
          </a>
        </div>
      </div>

      <div className="sl-bar">
        <a href={SIGNUP_URL} onClick={() => track('ClickRegister')}>FREE Dukan Register Karein</a>
      </div>
    </div>
  );
}
