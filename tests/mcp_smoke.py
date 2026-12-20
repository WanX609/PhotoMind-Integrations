"""Exercise the optional upstream stdio server inside a disposable root."""
import asyncio
import os
import shutil
import tempfile

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


async def smoke(root):
    server = StdioServerParameters(
        command=os.environ.get("PHOTOMIND_CLI") or shutil.which("impasto"),
        args=["mcp", "--root", root],
        env={"IMPASTO_LIVE": "0"},
    )
    async with stdio_client(server) as (reader, writer):
        async with ClientSession(reader, writer) as session:
            await session.initialize()
            names = {tool.name for tool in (await session.list_tools()).tools}
            expected = {"painting_reference", "create", "info", "preview", "find",
                        "apply", "navigate", "export"}
            if not expected <= names:
                raise RuntimeError(expected - names)
            project = {"project": "test.photomind"}
            created = await session.call_tool("create", dict(project, width=128, height=128))
            info = await session.call_tool("info", project)
            if created.isError or info.isError or not info.structuredContent["revision"]:
                raise RuntimeError("MCP create/info failed")
            if created.structuredContent["revision"] != info.structuredContent["revision"]:
                raise RuntimeError("MCP revision changed")
            print(f"MCP stdio: {len(names)} tools, create and info passed")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as root:
        asyncio.run(asyncio.wait_for(smoke(root), timeout=30))
