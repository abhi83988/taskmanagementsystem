import type { NextFunction, Request, RequestHandler, Response } from "express";
import createHttpError, { isHttpError } from "http-errors";

export const notFoundHandler = (_req: Request, _res: Response, next: NextFunction): void => {
  next(createHttpError(404, "Route not found"));
};

export const errorHandler = (
  err: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction
): void => {
  if (isHttpError(err)) {
    res.status(err.statusCode).json({
      message: err.message
    });
    return;
  }

  res.status(500).json({
    message: "Internal server error"
  });
};

export const asyncHandler = (fn: RequestHandler): RequestHandler =>
  (req: Request, res: Response, next: NextFunction): void => {
    Promise.resolve(fn(req, res, next)).catch(next);
  };
