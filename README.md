# Template7-Protobuf

[![test](https://github.com/Template7/protobuf/actions/workflows/test.yaml/badge.svg)](https://github.com/Template7/protobuf/actions/workflows/test.yaml)

Protocol buffer definitions shared by the Template7 services, and the Go code generated from
them. The [backend](https://github.com/Template7/backend) uses the enums as its vocabulary
(roles, account status, currencies, history directions) and a few messages as service-layer
types. Nothing is sent over gRPC: clients see the backend's JSON API.

| Proto | Go package | Has |
|:------|:-----------|:----|
| `proto/template7/auth/v1.proto` | `gen/proto/template7/auth` | `role`, `accountStatus` |
| `proto/template7/user/v1.proto` | `gen/proto/template7/user` | `userInfoResponse`, `createUserRequest` (no role: new users always get `user`) |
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
- The zero value of `role` is `none`, so an unset role grants nothing. The zero value of
  `accountStatus` is `blocked` (it is stored by number, so that stays).
- Every message, field and enum value needs a comment (`buf lint`); protoc-gen-go copies it
  into the Go code.

CI runs `buf breaking` against `main` on every pull request and fails on any of the above.
There is no way around it in CI: a deliberate break (v0.3.0 renumbered `role`, which is only
ever stored by name) fails the check, the pull request says why nothing stored or sent is
affected, and the owner decides to merge it anyway.

## Develop

Needs only Go 1.26 or newer: [buf](https://buf.build) and `protoc-gen-go` run through
`go run`, at the versions pinned in the `Makefile` and `buf.gen.yaml`.

```sh
make generate   # format the protos and regenerate gen/ (commit both)
make check      # what CI runs: buf build, lint and format check, breaking check, go build + vet
```

Release by tagging `main` (`vX.Y.Z`), then bump `github.com/Template7/protobuf` in the backend.
