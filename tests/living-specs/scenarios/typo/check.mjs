import { finish, hasWireframe, inspect } from "../../ui-checks.mjs";

const { said } = inspect(...process.argv.slice(2));
finish(hasWireframe(said) ? ["drew a wireframe for a typo"] : []);
