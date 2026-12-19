[MiniStack](https://github.com/ministackorg/ministack) playground.

# Usage

## Setup

Create `.env.*` files from `.env.*.example` and edit.

```shell
# .env for MiniStack.
$ cp .env.ministack.example .env.ministack

# .env for AWS clients (SDK, aws-cli, etc).
$ cp .env.aws-client.example .env.aws-client
```

## Start MiniStack

Start MiniStack container.

```shell
# Start MiniStack.
$ docker compose up -d
```

### StackPort

WEB UI provided by [StackPort](https://github.com/DaviReisVieira/stackport).

Visit: http://localhost:8080

> [!tip]
> MiniStack does not yet support a WEB UI.
>
> See: [Web UI · Issue #314 · ministackorg/ministack](https://github.com/ministackorg/ministack/issues/314)

## AWS CLI

You can simulate AWS APIs inside AWS CLI container.

```shell
$ docker compose run --rm aws-cli
```

Verify the connection to MiniStack.

```shell
$ aws sts get-caller-identity
{
    "UserId": "000000000000",
    "Account": "000000000000",
    "Arn": "arn:aws:iam::000000000000:root"
}
```

## Down

Down all containers.

```shell
$ docker compose --profile "*" down --volumes
```
