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

### Scripts

#### Create Aurora PostgreSQL

Create VPC and Aurora PostgreSQL Cluster.

```shell
$ docker compose run --rm aws-cli \
    /bin/bash /aws-cli/scripts/create_aurora_postgresql.sh

...

The Aurora PostgreSQL cluster is available at the following endpoint:
----------------------------------------------------------------------
 Endpoint: test-db-cluster.cluster-070b9090.us-east-1.rds.amazonaws.com:5432

 psql example: psql postgresql://postgres:postgres@test-db-cluster.cluster-070b9090.us-east-1.rds.amazonaws.com:5432/test_db
----------------------------------------------------------------------
```

You can access the Ausora PostgreSQL cluster as long as the container network
`ministack` is connected.

You can connect to the cluster using the `psql` connection string that appeared
last in the output:

```shell
$ docker compose run --rm psql \
    psql postgresql://postgres:postgres@test-db-cluster.cluster-070b9090.us-east-1.rds.amazonaws.com:5432/test_db

psql (18.7)
SSL connection (protocol: TLSv1.3, cipher: TLS_AES_256_GCM_SHA384, compression: off, ALPN: postgresql)
Type "help" for help.
```

```sql
test_db=# SELECT VERSION();
                                         version
-----------------------------------------------------------------------------------------
 PostgreSQL 18.7 on x86_64-pc-linux-musl, compiled by gcc (Alpine 15.2.0) 15.2.0, 64-bit
(1 row)

test_db=# \q
```

## Down

Down all containers.

```shell
$ docker compose --profile "*" down --volumes
```
