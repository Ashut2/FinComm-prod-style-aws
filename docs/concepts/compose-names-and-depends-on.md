# Compose: service names, address variables and `depends_on`

Noted: 2026-12-14. Comes from my mistakes in [sl-006](../scratch-logs/sl-006.md).

## The story: a shop where everyone answers to a name

Picture the stack as a small shop.

- Every worker has a **name badge**. The badge is the **service name** in `compose.yaml` (`cart`, `valkey-cart`, `currency`). The shop's phone system looks people up by badge. This is Compose's built-in DNS.
- Workers keep **sticky notes** with phone numbers. Each note is an **environment variable**, like `VALKEY_ADDR`. The label on the note is the variable name. The number written on it is the value. **The value must be a badge name that exists, plus a port.**
- A worker may need someone else to be **ready** before they start. That is `depends_on`.

### Mistake 1: a stray `0`

I wrote `product_catalog:0` on the waiting list. In YAML, `name:` followed by nothing means "the details are on the next lines." The `0` said "the answer is 0", so the indented lines under it made no sense. The shop never opened.

Lesson: the error pointed at line 67, but the mistake was on line 66. A parser reports where it got confused, which can be after the real mistake.

### Mistake 2: the sticky note named a worker who doesn't exist

The cart's note said `VALKEY_ADDR: "valkey_addr:6379"`. But nobody wears the badge `valkey_addr`. The worker is called **`valkey-cart`**.

- Left side (`VALKEY_ADDR`): the label of the note, which the cart code reads.
- Right side (`valkey-cart:6379`): the badge name (the service) and the room number (the port).

Lesson: a variable name is just a label. The **value** is where you must use a real service name.

### Mistake 3: the cart waited for the wrong person

I wrote `depends_on: currency` for the cart. The cart never calls currency, so it waited for someone irrelevant. What it needs is its notebook, `valkey-cart`.

There was a second problem. `condition: service_healthy` means "wait until the other worker has passed their health check." That only works if the other service **has** a `healthcheck`. `valkey-cart` has one, and `currency` doesn't.

| Condition | Waits until |
|---|---|
| `service_started` | the container is running (it may not be ready) |
| `service_healthy` | the container passed its `healthcheck` |
| `service_completed_successfully` | the container finished and exited with 0 |

### Gap 4: the front desk didn't wait for the cart

The frontend uses `CART_ADDR`, but didn't list `cart` in `depends_on`. Without it, the frontend can start before the cart exists. It isn't an error on its own, but it is a race.

## Rules to remember

1. Services find each other by **service name**, not `localhost`. Inside a container, `localhost` is only itself.
2. Variable name on the left, **service name + port** in the value.
3. `depends_on` lists who you actually **call**.
4. `service_healthy` needs a `healthcheck` on the dependency.
5. `docker compose config -q` checks the **shape** of the file only. It can't tell that `valkey_addr` is the wrong name.

## Sources (checked)

- [Control startup order](https://docs.docker.com/compose/how-tos/startup-order/): the three `condition` values, and that "healthy" is defined by a `healthcheck`.
- [Networking in Compose](https://docs.docker.com/compose/how-tos/networking/): services reach each other by service name. The page notes this does not work with `network_mode: host`.

## Recall (without looking, after 1, 3 and 7 days)

1. Why can the frontend reach the cart at `cart:7070` but not at `localhost:7070`?
2. In `VALKEY_ADDR: "valkey-cart:6379"`, which part is the label and which is a service name?
3. What does `service_healthy` need that `service_started` doesn't?
4. Why did the YAML error point at line 67 when the mistake was on line 66?
