export class ApiError extends Error {
  status: number;

  constructor(message: string, status: number) {
    super(message);
    this.status = status;
  }
}

export async function request<T>(
  path: string,
  method: string,
  body?: unknown,
  token?: string | null,
): Promise<T> {
  const response = await fetch("/api/" + path, {
    method,
    headers: {
      "Content-Type": "application/json",
      ...(token && { Authorization: "Bearer " + token }),
    },
    body: JSON.stringify(body),
  });
  if (response.status === 204) return undefined as T;
  const data: unknown = await response
    .json()
    .catch(() => ({ error: "Cannot reach the API. Try again." }));
  if (!response.ok) {
    const message =
      typeof data === "object" &&
      data !== null &&
      "error" in data &&
      typeof data.error === "string"
        ? data.error
        : "";
    throw new ApiError(message, response.status);
  }
  return data as T;
}
