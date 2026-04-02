import bcrypt from "bcryptjs";
import createHttpError from "http-errors";
import { prisma } from "../config/prisma.js";
import { signAccessToken, signRefreshToken, verifyRefreshToken } from "./jwt.js";

const SALT_ROUNDS = 12;

const hashRefreshToken = async (token: string): Promise<string> => bcrypt.hash(token, SALT_ROUNDS);

const verifyRefreshTokenHash = async (token: string, hash: string): Promise<boolean> =>
  bcrypt.compare(token, hash);

export const registerUser = async (name: string, email: string, password: string) => {
  const existing = await prisma.user.findUnique({ where: { email } });
  if (existing) {
    throw createHttpError(409, "Email is already registered");
  }

  const passwordHash = await bcrypt.hash(password, SALT_ROUNDS);

  const user = await prisma.user.create({
    data: { name, email, passwordHash },
    select: { id: true, name: true, email: true }
  });

  return user;
};

export const loginUser = async (email: string, password: string) => {
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user) {
    throw createHttpError(401, "Invalid credentials");
  }

  const isPasswordValid = await bcrypt.compare(password, user.passwordHash);
  if (!isPasswordValid) {
    throw createHttpError(401, "Invalid credentials");
  }

  const accessToken = signAccessToken(user.id, user.email);
  const { token: refreshToken, tokenId } = signRefreshToken(user.id);
  const tokenHash = await hashRefreshToken(refreshToken);

  await prisma.refreshToken.create({
    data: {
      tokenId,
      tokenHash,
      userId: user.id,
      expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000)
    }
  });

  return {
    user: { id: user.id, name: user.name, email: user.email },
    accessToken,
    refreshToken
  };
};

export const refreshUserToken = async (refreshToken: string) => {
  let payload;
  try {
    payload = verifyRefreshToken(refreshToken);
  } catch {
    throw createHttpError(401, "Invalid refresh token");
  }

  const stored = await prisma.refreshToken.findUnique({
    where: { tokenId: payload.tokenId },
    include: { user: true }
  });

  if (!stored || stored.revokedAt || stored.expiresAt < new Date()) {
    throw createHttpError(401, "Refresh token expired or revoked");
  }

  const validHash = await verifyRefreshTokenHash(refreshToken, stored.tokenHash);
  if (!validHash) {
    throw createHttpError(401, "Invalid refresh token");
  }

  await prisma.refreshToken.update({
    where: { tokenId: payload.tokenId },
    data: { revokedAt: new Date() }
  });

  const accessToken = signAccessToken(stored.user.id, stored.user.email);
  const { token: nextRefreshToken, tokenId: nextTokenId } = signRefreshToken(stored.user.id);
  const nextHash = await hashRefreshToken(nextRefreshToken);

  await prisma.refreshToken.create({
    data: {
      tokenId: nextTokenId,
      tokenHash: nextHash,
      userId: stored.user.id,
      expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000)
    }
  });

  return {
    accessToken,
    refreshToken: nextRefreshToken,
    user: { id: stored.user.id, name: stored.user.name, email: stored.user.email }
  };
};

export const logoutUser = async (refreshToken?: string) => {
  if (!refreshToken) {
    return;
  }

  try {
    const payload = verifyRefreshToken(refreshToken);
    await prisma.refreshToken.updateMany({
      where: { tokenId: payload.tokenId, revokedAt: null },
      data: { revokedAt: new Date() }
    });
  } catch {
    return;
  }
};
