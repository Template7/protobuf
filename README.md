# Template7-Protobuf

[![test](https://github.com/Template7/protobuf/actions/workflows/test.yaml/badge.svg)](https://github.com/Template7/protobuf/actions/workflows/test.yaml)

Protocol buffer definitions shared by the Template7 services, and the Go code generated from
them. The [backend](https://github.com/Template7/backend) uses the enums as its vocabulary
(roles, account status, currencies, history directions) and a few messages as service-layer
types. Nothing is sent over gRPC: clients see the backend's JSON API.

| Proto | Go package | Has |
|:------|:-----------|:----|
| `proto/template7/auth/v1.proto` | `gen/proto/template7/auth` | `role`, `accountStatus` |
| `proto/template7/user/v1.proto` | `gen/proto/template7/user` | `userInfoResponse`, `createUserRequest` |
| `proto/template7/wallet/v1.proto` | `gen/proto/template7/wallet` | `currency`, `direction`, `wallet`, `balance`, `balanceHistory` |

```sh
go get github.com/Template7/protobuf@latest
```

## Changing a definition

Numbers and names are stored, so they are for good:

- **`accountStatus` is stored by number** (the users table). Renumbering a value changes every
  stored account's status.
- **Enum names are stored and sent as text**: roles in the RBAC policies, currencies and
  directions in the database and the JSON API.
- So never renumber or rename a field or enum value. To retire one, delete it and `reserved`
  its number and name.
- Watch out: the zero value of `role` is `admin` and of `accountStatus` is `blocked`, so an
  unset value is not harmless. Always check the error that comes with a role.

CI runs `buf breaking` against `main` on every pull request and fails on any of the above.

## Develop

Needs only Go 1.26 or newer: [buf](https://buf.build) and `protoc-gen-go` run through
`go run`, at the versions pinned in the `Makefile` and `buf.gen.yaml`.

```sh
make generate   # format the protos and regenerate gen/ (commit both)
make check      # what CI runs: buf build + format check, breaking check, go build + vet
```

Release by tagging `main` (`vX.Y.Z`), then bump `github.com/Template7/protobuf` in the backend.
