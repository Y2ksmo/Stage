"use client";

import { usePathname } from "next/navigation";
import { Footer } from "./Footer";
import { Header } from "./Header";

export function SiteChrome({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const orbital = pathname === "/globe" || pathname.startsWith("/globe/");

  if (orbital) return children;

  return (
    <>
      <a href="#main" className="skip-link">Ga naar de inhoud</a>
      <Header />
      <div id="main" tabIndex={-1}>{children}</div>
      <Footer />
    </>
  );
}
