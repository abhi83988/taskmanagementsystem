import type { Request, Response } from "express";
import createHttpError from "http-errors";
import { env } from "../config/env.js";
import { loginSchema, registerSchema } from "./auth.schema.js";
import { loginUser, logoutUser, refreshUserToken, registerUser } from "./auth.service.js";

const refreshCookieOptions = {
  httpOnly: true,
  sameSite: "lax" as const,
  secure: env.NODE_ENV === "production",
  path: "/auth",
  maxAge: 7 * 24 * 60 * 60 * 1000
};

export const register = async (req: Request, res: Response) => {
  const parsed = registerSchema.safeParse(req.body);
  if (!parsed.success) {
    throw createHttpError(400, parsed.error.issues[0]?.message ?? "Invalid payload");
  }

  const user = await registerUser(parsed.data.name, parsed.data.email, parsed.data.password);
  res.status(201).json({ user });
};

export const login = async (req: Request, res: Response) => {
  const parsed = loginSchema.safeParse(req.body);
  if (!parsed.success) {
    throw createHttpError(400, parsed.error.issues[0]?.message ?? "Invalid payload");
  }

  const { user, accessToken, refreshToken } = await loginUser(parsed.data.email, parsed.data.password);

  res.cookie(env.REFRESH_COOKIE_NAME, refreshToken, refreshCookieOptions);
  res.status(200).json({ user, accessToken });
};

export const refresh = async (req: Request, res: Response) => {
  const refreshToken = req.cookies?.[env.REFRESH_COOKIE_NAME] as string | undefined;
  if (!refreshToken) {
    throw createHttpError(401, "Refresh token not found");
  }

  const { accessToken, refreshToken: nextRefreshToken, user } = await refreshUserToken(refreshToken);
  res.cookie(env.REFRESH_COOKIE_NAME, nextRefreshToken, refreshCookieOptions);
  res.status(200).json({ user, accessToken });
};

export const logout = async (req: Request, res: Response) => {
  const refreshToken = req.cookies?.[env.REFRESH_COOKIE_NAME] as string | undefined;
  await logoutUser(refreshToken);
  res.clearCookie(env.REFRESH_COOKIE_NAME, { ...refreshCookieOptions, maxAge: undefined });
  res.status(200).json({ message: "Logged out" });
};
