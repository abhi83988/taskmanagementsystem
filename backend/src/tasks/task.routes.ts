import { Router } from "express";
import { asyncHandler } from "../common/http.js";
import { requireAuth } from "../auth/auth.middleware.js";
import { createTask, deleteTask, getTask, listTasks, toggleTask, updateTask } from "./task.controller.js";

export const taskRouter = Router();

taskRouter.use(requireAuth);
taskRouter.get("/", asyncHandler(listTasks));
taskRouter.post("/", asyncHandler(createTask));
taskRouter.get("/:id", asyncHandler(getTask));
taskRouter.patch("/:id", asyncHandler(updateTask));
taskRouter.delete("/:id", asyncHandler(deleteTask));
taskRouter.patch("/:id/toggle", asyncHandler(toggleTask));
