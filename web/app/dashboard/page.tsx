"use client";

import { useEffect, useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import toast from "react-hot-toast";
import api from "@/lib/api";
import { clearAccessToken, getAccessToken } from "@/lib/auth";
import type { Task, TaskListResponse } from "@/lib/types";

type NewTaskInput = {
  title: string;
  description: string;
};

const initialTaskInput: NewTaskInput = {
  title: "",
  description: ""
};

export default function DashboardPage() {
  const router = useRouter();
  const [tasks, setTasks] = useState<Task[]>([]);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState<"ALL" | "PENDING" | "COMPLETED">("ALL");
  const [loading, setLoading] = useState(false);
  const [creating, setCreating] = useState(false);
  const [newTask, setNewTask] = useState<NewTaskInput>(initialTaskInput);
  const [editingTaskId, setEditingTaskId] = useState<string | null>(null);
  const [editingTitle, setEditingTitle] = useState("");
  const [editingDescription, setEditingDescription] = useState("");

  const canPrev = useMemo(() => page > 1, [page]);
  const canNext = useMemo(() => page < totalPages, [page, totalPages]);

  const fetchTasks = async (overridePage?: number) => {
    setLoading(true);
    try {
      const token = getAccessToken();
      if (!token) {
        router.push("/login");
        return;
      }

      const targetPage = overridePage ?? page;
      const res = await api.get<TaskListResponse>("/tasks", {
        params: {
          page: targetPage,
          limit: 8,
          search: search || undefined,
          status: status === "ALL" ? undefined : status
        }
      });
      setTasks(res.data.items);
      setTotalPages(res.data.meta.totalPages || 1);
      setPage(targetPage);
    } catch (error: any) {
      toast.error(error?.response?.data?.message ?? "Failed to load tasks");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (!getAccessToken()) {
      router.push("/login");
      return;
    }
    void fetchTasks(1);
  }, [search, status]);

  const createTask = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setCreating(true);
    try {
      await api.post("/tasks", {
        title: newTask.title,
        description: newTask.description || null
      });
      setNewTask(initialTaskInput);
      toast.success("Task added");
      await fetchTasks(1);
    } catch (error: any) {
      toast.error(error?.response?.data?.message ?? "Create failed");
    } finally {
      setCreating(false);
    }
  };

  const logout = async () => {
    try {
      await api.post("/auth/logout");
    } finally {
      clearAccessToken();
      router.push("/login");
    }
  };

  const toggleTask = async (id: string) => {
    try {
      await api.patch(`/tasks/${id}/toggle`);
      toast.success("Status updated");
      await fetchTasks();
    } catch (error: any) {
      toast.error(error?.response?.data?.message ?? "Toggle failed");
    }
  };

  const removeTask = async (id: string) => {
    try {
      await api.delete(`/tasks/${id}`);
      toast.success("Task deleted");
      await fetchTasks();
    } catch (error: any) {
      toast.error(error?.response?.data?.message ?? "Delete failed");
    }
  };

  const startEdit = (task: Task) => {
    setEditingTaskId(task.id);
    setEditingTitle(task.title);
    setEditingDescription(task.description ?? "");
  };

  const saveEdit = async () => {
    if (!editingTaskId) {
      return;
    }
    try {
      await api.patch(`/tasks/${editingTaskId}`, {
        title: editingTitle,
        description: editingDescription || null
      });
      setEditingTaskId(null);
      setEditingTitle("");
      setEditingDescription("");
      toast.success("Task updated");
      await fetchTasks();
    } catch (error: any) {
      toast.error(error?.response?.data?.message ?? "Update failed");
    }
  };

  return (
    <main className="page">
      <div className="dashboard-shell fade-up">
        <div className="toolbar">
          <h1>Task Dashboard</h1>
          <div className="row">
            <input
              placeholder="Search by title"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
            <select value={status} onChange={(e) => setStatus(e.target.value as any)}>
              <option value="ALL">All</option>
              <option value="PENDING">Pending</option>
              <option value="COMPLETED">Completed</option>
            </select>
            <button className="secondary" onClick={logout}>
              Logout
            </button>
          </div>
        </div>

        <form className="form-card" onSubmit={createTask}>
          <h2>Add task</h2>
          <input
            placeholder="Task title"
            value={newTask.title}
            onChange={(e) => setNewTask((prev) => ({ ...prev, title: e.target.value }))}
            required
          />
          <textarea
            placeholder="Description"
            value={newTask.description}
            onChange={(e) => setNewTask((prev) => ({ ...prev, description: e.target.value }))}
          />
          <button type="submit" disabled={creating}>
            {creating ? "Adding..." : "Add task"}
          </button>
        </form>

        {loading && <div className="toolbar">Loading tasks...</div>}

        {!loading &&
          tasks.map((task) => (
            <article key={task.id} className="task-card fade-up">
              <div>
                {editingTaskId === task.id ? (
                  <>
                    <input value={editingTitle} onChange={(e) => setEditingTitle(e.target.value)} />
                    <textarea
                      value={editingDescription}
                      onChange={(e) => setEditingDescription(e.target.value)}
                    />
                  </>
                ) : (
                  <>
                    <h3>{task.title}</h3>
                    <p>{task.description || "No description"}</p>
                  </>
                )}
                <span className={`badge ${task.status === "COMPLETED" ? "completed" : "pending"}`}>
                  {task.status}
                </span>
              </div>
              <div>
                {editingTaskId === task.id ? (
                  <div className="row">
                    <button type="button" onClick={saveEdit}>
                      Save
                    </button>
                    <button
                      type="button"
                      className="secondary"
                      onClick={() => setEditingTaskId(null)}
                    >
                      Cancel
                    </button>
                  </div>
                ) : (
                  <div className="row">
                    <button type="button" className="secondary" onClick={() => startEdit(task)}>
                      Edit
                    </button>
                    <button type="button" onClick={() => toggleTask(task.id)}>
                      Toggle
                    </button>
                    <button type="button" className="danger" onClick={() => removeTask(task.id)}>
                      Delete
                    </button>
                  </div>
                )}
              </div>
            </article>
          ))}

        {!loading && tasks.length === 0 && <div className="toolbar">No tasks found</div>}

        <div className="toolbar row">
          <button
            type="button"
            className="secondary"
            disabled={!canPrev}
            onClick={() => fetchTasks(page - 1)}
          >
            Previous
          </button>
          <div style={{ alignSelf: "center", textAlign: "center", width: "100%" }}>
            Page {page} of {totalPages}
          </div>
          <button
            type="button"
            className="secondary"
            disabled={!canNext}
            onClick={() => fetchTasks(page + 1)}
          >
            Next
          </button>
        </div>
      </div>
    </main>
  );
}
