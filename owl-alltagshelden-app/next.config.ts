import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // better-sqlite3 lädt ein natives Binary – muss von Next.js unverändert
  // in Server-Bundles übernommen werden statt gebündelt zu werden.
  serverExternalPackages: ["better-sqlite3"],
};

export default nextConfig;
