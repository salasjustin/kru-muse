# Containers API

Control the container from its Durable Object through `this.ctx.container`, the [Durable Object Container API](https://developers.cloudflare.com/containers/api/durable-object-container/index.md). The `@cloudflare/containers` package and its `Container` class are deprecated; for an app that still uses them, read [Migrate from the Container class](https://developers.cloudflare.com/containers/guides/migrate-to-durable-object-container-api/index.md), which maps each helper to its replacement.

| Task | Documentation |
| --- | --- |
| Forward HTTP or WebSocket requests, or communicate over TCP | [`getTcpPort()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#gettcpport) |
| Start, signal, or destroy a container | [`start()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#start), [`signal()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#signal), and [`destroy()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#destroy); `start()` doesn't wait for a port, so check readiness with [`getTcpPort()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#gettcpport) |
| React to exit or errors | [`monitor()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#monitor) |
| Check whether it runs, or keep it running while idle | [`running`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#running) and [`setInactivityTimeout()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#setinactivitytimeout) |
| Schedule callbacks | [Durable Object alarms](https://developers.cloudflare.com/durable-objects/api/alarms/index.md) |
| Address named instances, or spread requests over a fixed pool | [Scaling and routing](https://developers.cloudflare.com/containers/configuration/scaling-and-routing/index.md) |
