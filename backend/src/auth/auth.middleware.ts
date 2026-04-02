import type { NextFunction, Request, RequestHandler, Response } from "express";
import createHttpError from "http-errors";
import { verifyAccessToken } from "./jwt.js";

export const requireAuth: RequestHandler = (req: Request, _res: Response, next: NextFunction): void => {
  const header = req.headers.authorization;
  if (!header || !header.startsWith("Bearer ")) {
    next(createHttpError(401, "Missing authorization token"));
    return;
  }

  const token = header.slice(7);

  try {
    const payload = verifyAccessToken(token);
    (req as Request & { user: { id: string; email: string } }).user = {
      id: payload.sub,
      email: payload.email
    };
    next();
  } catch {
    next(createHttpError(401, "Invalid or expired access token"));
  }
};
