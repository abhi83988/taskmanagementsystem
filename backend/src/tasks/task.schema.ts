import { z } from "zod";

const taskStatusSchema = z.enum(["PENDING", "COMPLETED"]);

export const createTaskSchema = z.object({
  title: z.string().trim().min(1).max(200),
  description: z.string().trim().max(1000).optional().nullable()
});

export const updateTaskSchema = z
  .object({
    title: z.string().trim().min(1).max(200).optional(),
    description: z.string().trim().max(1000).optional().nullable(),
    status: taskStatusSchema.optional()
  })
  .refine((data) => Object.keys(data).length > 0, "At least one field must be provided");

export const taskQuerySchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(50).default(10),
  status: taskStatusSchema.optional(),
  search: z.string().trim().max(200).optional()
});
