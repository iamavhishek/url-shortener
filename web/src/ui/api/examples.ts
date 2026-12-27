export const languages = [
  "cURL",
  "JavaScript",
  "Python",
  "Go",
  "C#",
  "Dart",
] as const;
export type Language = (typeof languages)[number];

export type Endpoint = {
  title: string;
  method: "GET" | "POST" | "DELETE";
  path: string;
  about: string;
  body?: Record<string, string>;
  /** Null means the call answers 204 with no body. */
  response: object | null;
};

function link(origin: string) {
  return {
    code: "spring-sale",
    url: "https://example.org/spring",
    clicks: 120,
    created: "2026-12-01T09:30:00Z",
    daily: [4, 6, 3, 8, 9, 7, 12, 10, 8, 11, 9, 13, 12, 8],
    shortUrl: origin + "/s/spring-sale",
  };
}

export function endpoints(origin: string): Endpoint[] {
  return [
    {
      title: "Create a link",
      method: "POST",
      path: "/links",
      about:
        "The alias is optional: 3–40 letters, digits, hyphens or underscores. A taken alias answers 409.",
      body: { url: "https://example.org/spring", alias: "spring-sale" },
      response: { ...link(origin), clicks: 0, daily: Array(14).fill(0) },
    },
    {
      title: "List links",
      method: "GET",
      path: "/links",
      about:
        "All your links, newest first. daily holds the clicks of the last 14 UTC days.",
      response: { links: [link(origin)] },
    },
    {
      title: "Get a link",
      method: "GET",
      path: "/links/spring-sale",
      about: "One of your links, by its code.",
      response: link(origin),
    },
    {
      title: "Delete a link",
      method: "DELETE",
      path: "/links/spring-sale",
      about:
        "The short link stops working and its clicks are deleted. Answers 204 with no body.",
      response: null,
    },
    {
      title: "Read analytics",
      method: "GET",
      path: "/analytics?code=spring-sale&days=30",
      about:
        "days is 7, 30, 90 or all. Leave out code for all links. Add excludeBots=true to skip likely bots. The full answer also has campaigns, browsers and more. Shown shortened.",
      response: {
        start: "2026-11-27T00:00:00Z",
        total: 120,
        previous: 84,
        daily: [2, 5, 3],
        breakdown: { countries: [{ name: "Nepal", count: 48 }] },
        recent: [],
      },
    },
  ];
}

function go({ method, body }: Endpoint, url: string): string {
  const remove = method === "DELETE";
  const imports = [
    "fmt",
    ...(remove ? [] : ["io"]),
    "log",
    "net/http",
    "os",
    ...(body ? ["strings"] : []),
  ];
  return `package main

import (
${imports.map((name) => `\t"${name}"`).join("\n")}
)

func main() {
${body ? `\tbody := strings.NewReader(\`${JSON.stringify(body)}\`)\n` : ""}\treq, err := http.NewRequest("${method}", "${url}", ${body ? "body" : "nil"})
\tif err != nil {
\t\tlog.Fatal(err)
\t}
\treq.Header.Set("Authorization", "Bearer "+os.Getenv("SNIP_API_KEY"))
${body ? '\treq.Header.Set("Content-Type", "application/json")\n' : ""}
\tres, err := http.DefaultClient.Do(req)
\tif err != nil {
\t\tlog.Fatal(err)
\t}
\tdefer res.Body.Close()
${
  remove
    ? "\tfmt.Println(res.StatusCode)"
    : `\tdata, err := io.ReadAll(res.Body)
\tif err != nil {
\t\tlog.Fatal(err)
\t}
\tfmt.Println(string(data))`
}
}`;
}

function csharp({ method, body }: Endpoint, url: string): string {
  const call = { GET: "GetAsync", POST: "PostAsJsonAsync", DELETE: "DeleteAsync" };
  const fields = Object.entries(body ?? {})
    .map(([name, value]) => `        ${name} = "${value}",\n`)
    .join("");
  return `using System.Net.Http.Headers;
${body ? "using System.Net.Http.Json;\n" : ""}
using var client = new HttpClient();
client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue(
    "Bearer", Environment.GetEnvironmentVariable("SNIP_API_KEY"));

var response = await client.${call[method]}(
    "${url}"${body ? `,\n    new\n    {\n${fields}    }` : ""});
Console.WriteLine(${method === "DELETE" ? "(int)response.StatusCode" : "await response.Content.ReadAsStringAsync()"});`;
}

function dart({ method, body }: Endpoint, url: string): string {
  const fields = Object.entries(body ?? {})
    .map(([name, value]) => `      '${name}': '${value}',\n`)
    .join("");
  return `// Run this first: dart pub add http
${body ? "import 'dart:convert';\n" : ""}import 'dart:io';

import 'package:http/http.dart' as http;

Future<void> main() async {
  final response = await http.${method.toLowerCase()}(
    Uri.parse('${url}'),
    headers: {
      'Authorization': 'Bearer \${Platform.environment['SNIP_API_KEY']}',
${body ? "      'Content-Type': 'application/json',\n" : ""}    },
${body ? `    body: jsonEncode({\n${fields}    }),\n` : ""}  );
  print(response.${method === "DELETE" ? "statusCode" : "body"});
}`;
}

export function snippet(
  endpoint: Endpoint,
  base: string,
  language: Language,
): string {
  const { method, path, body } = endpoint;
  const url = base + path;
  const json = JSON.stringify(body);
  if (language === "Go") return go(endpoint, url);
  if (language === "C#") return csharp(endpoint, url);
  if (language === "Dart") return dart(endpoint, url);
  if (language === "cURL")
    return [
      method === "GET" ? `curl "${url}"` : `curl -X ${method} "${url}"`,
      `  -H "Authorization: Bearer $SNIP_API_KEY"`,
      ...(body ? [`  -H "Content-Type: application/json"`, `  -d '${json}'`] : []),
    ].join(" \\\n");
  if (language === "JavaScript")
    return `const response = await fetch("${url}", {
${method === "GET" ? "" : `  method: "${method}",\n`}  headers: {
    Authorization: \`Bearer \${process.env.SNIP_API_KEY}\`,${body ? '\n    "Content-Type": "application/json",' : ""}
  },${body ? `\n  body: JSON.stringify(${JSON.stringify(body, null, 2).replaceAll("\n", "\n  ")}),` : ""}
});
${method === "DELETE" ? "console.log(response.status);" : "console.log(await response.json());"}`;
  return `import os
import requests

response = requests.${method.toLowerCase()}(
    "${url}",
    headers={"Authorization": f"Bearer {os.environ['SNIP_API_KEY']}"},${body ? `\n    json=${JSON.stringify(body, null, 4).replaceAll("\n", "\n    ")},` : ""}
)
print(${method === "DELETE" ? "response.status_code" : "response.json()"})`;
}
