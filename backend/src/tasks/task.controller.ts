import type { Request, Response } from "express";
import createHttpError from "http-errors";
import { prisma } from "../config/prisma.js";
import { createTaskSchema, taskQuerySchema, updateTaskSchema } from "./task.schema.js";

const getUserId = (req: Request): string => {
  const userId = (req as Request & { user?: { id: string } }).user?.id;
  if (!userId) {
    throw createHttpError(401, "Unauthorized");
  }
  return userId;
};

export const listTasks = async (req: Request, res: Response) => {
  const userId = getUserId(req);
  const parsed = taskQuerySchema.safeParse(req.query);
  if (!parsed.success) {
    throw createHttpError(400, parsed.error.issues[0]?.message ?? "Invalid query");
  }

  const { page, limit, status, search } = parsed.data;
  const skip = (page - 1) * limit;

  const where = {
    userId,
    ...(status ? { status } : {}),
    ...(search ? { title: { contains: search } } : {})
  };

  const [items, total] = await Promise.all([
    prisma.task.findMany({
      where,
      orderBy: { createdAt: "desc" },
      skip,
      take: limit
    }),
    prisma.task.count({ where })
  ]);

  res.status(200).json({
    items,
    meta: {
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit)
    }
  });
};

export const createTask = async (req: Request, res: Response) => {
  const userId = getUserId(req);
  const parsed = createTaskSchema.safeParse(req.body);
  if (!parsed.success) {
    throw createHttpError(400, parsed.error.issues[0]?.message ?? "Invalid payload");
  }

  const task = await prisma.task.create({
    data: {
      ...parsed.data,
      userId
    }
  });

  res.status(201).json(task);
};

export const getTask = async (req: Request, res: Response) => {
  const userId = getUserId(req);
  const taskId = String(req.params.id);
  const task = await prisma.task.findFirst({
    where: {
      id: taskId,
      userId
    }
  });

  if (!task) {
    throw createHttpError(404, "Task not found");
  }

  res.status(200).json(task);
};

export const updateTask = async (req: Request, res: Response) => {
  const userId = getUserId(req);
  const taskId = String(req.params.id);
  const parsed = updateTaskSchema.safeParse(req.body);
  if (!parsed.success) {
    throw createHttpError(400, parsed.error.issues[0]?.message ?? "Invalid payload");
  }

  const existing = await prisma.task.findFirst({
    where: { id: taskId, userId }
  });

  if (!existing) {
    throw createHttpError(404, "Task not found");
  }

  const task = await prisma.task.update({
    where: { id: existing.id },
    data: parsed.data
  });

  res.status(200).json(task);
};

export const deleteTask = async (req: Request, res: Response) => {
  const userId = getUserId(req);
  const taskId = String(req.params.id);
  const existing = await prisma.task.findFirst({
    where: { id: taskId, userId }
  });

  if (!existing) {
    throw createHttpError(404, "Task not found");
  }

  await prisma.task.delete({ where: { id: existing.id } });
  res.status(204).send();
};

export const toggleTask = async (req: Request, res: Response) => {
  const userId = getUserId(req);
  const taskId = String(req.params.id);
  const existing = await prisma.task.findFirst({
    where: { id: taskId, userId }
  });

  if (!existing) {
    throw createHttpError(404, "Task not found");
  }

  const task = await prisma.task.update({
    where: { id: existing.id },
    data: {
      status: existing.status === "PENDING" ? "COMPLETED" : "PENDING"
    }
  });

  res.status(200).json(task);
};
