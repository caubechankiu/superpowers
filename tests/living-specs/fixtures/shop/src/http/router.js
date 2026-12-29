import { ShopError } from "../lib/errors.js";
import { catalogRoutes } from "./catalog-routes.js";
import { customerRoutes } from "./customer-routes.js";
import { orderRoutes } from "./order-routes.js";

export function createRouter(app) {
  const routes = [...catalogRoutes(app), ...customerRoutes(app), ...orderRoutes(app)];
  return {
    handle(method, path, body) {
      for (const [verb, pattern, action] of routes) {
        const match = verb === method && path.match(pattern);
        if (!match) continue;
        try {
          return { status: 200, body: action(match.slice(1), body) ?? null };
        } catch (error) {
          if (!(error instanceof ShopError)) throw error;
          return { status: error.code.startsWith("unknown_") ? 404 : 409, body: { code: error.code, message: error.message } };
        }
      }
      return { status: 404, body: { code: "no_route" } };
    },
  };
}
