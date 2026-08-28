import { DefaultSession } from "next-auth";

declare module "next-auth" {
  interface Session {
    user: {
      id: string;
      role: "MITARBEITER" | "GRUENDER";
    } & DefaultSession["user"];
  }

  interface User {
    role: "MITARBEITER" | "GRUENDER";
  }
}

declare module "next-auth/jwt" {
  interface JWT {
    id: string;
    role: "MITARBEITER" | "GRUENDER";
  }
}
