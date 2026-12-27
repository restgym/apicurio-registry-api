# Apicurio Registry for RESTgym

The integration of Apicurio Registry in [RESTgym](https://github.com/restgym/restgym). It is a Git submodule of RESTgym (`apis/apicurio-registry/`) and does not work on its own.

## The API

Registry of schemas and API designs (e.g., Avro, Protobuf, JSON Schema, OpenAPI), tested through its v3 REST API.

- **Version:** 3.3.3
- **Original repository:** https://github.com/Apicurio/apicurio-registry
- **License:** Apache-2.0
- **Domain:** Software engineering
- **Technology:** Java 21, Quarkus 3.33.3.1, H2 (in-memory)
- **Original specification:** OpenAPI 3.0, written by the developers of the API
- **Operations:** 120 (of the 132 of the original specification)
- **Authentication:** None (optional in the API, and disabled by default)
- **External services:** None

## How RESTgym runs it

The API runs on port 8080 with its default configuration: data in memory and no authentication. The database is empty at each start.

RESTgym also enables the features that are disabled by default and need no external service, so that more operations can be tested:

- deletion of groups, artifacts and versions
- update of the content of draft versions
- usage telemetry, recorded only in the database of the registry
- A2A agent cards, MCP tools, AI catalog and ARD

Only the v3 REST API is tested. The application also serves the v2 API and the Confluent compatibility APIs, which are not in the specification.

## Changes to the API

None.

## Specifications

| Folder in `specifications/` | Content | Operations |
|---|---|---|
| `original/` | As provided by the API, unchanged | 132 |
| `standardized/` | The original adapted to RESTgym, given to the tools by default | 120 |
| `corrected/` | The standardized one, fixed to match the implementation | 120 |

### Original

OpenAPI 3.0.3 in JSON, written by hand by the developers of the API.

Source: [`common/src/main/resources/META-INF/openapi.json`](https://github.com/Apicurio/apicurio-registry/blob/688e5b50216080b391cff4918fc83d3312115620/common/src/main/resources/META-INF/openapi.json) in the original repository.

### Standardized

Changes from the original:

- **Server:** `http://localhost:8080` is added, since the original has no server.
- **Base path:** `/apis/registry/v3` is added to the paths (e.g., `/apis/registry/v3/groups` instead of `/groups`), for the tools that do not handle base paths.
- **Extension `x-codegen-contextRoot`:** it is removed from `paths`, since some tools read it as a path and crash. It only repeats the base path.
- **12 operations removed:** they always answer the same error in the configuration that RESTgym runs. The API still serves them.

| Removed operations (under `/apis/registry/v3`) | Answer | Reason |
|---|---|---|
| Role mappings (5): `/admin/roleMappings` and `/admin/roleMappings/{principalId}` | 403 | They need authentication, and so an external identity provider |
| GitOps (6): `/admin/gitops/...` | 409 | They need the data of the registry to be in a Git repository |
| Snapshots (1): `POST /admin/snapshots` | 500 | They need a Kafka broker |

### Corrected

Changes from the standardized specification:

- **`POST /apis/registry/v3/admin/import`:** it answers 204, not 201.
- **Response 400:** it is added to the operations that check their identifiers or their body, but did not declare it.
- **Response 404:** it is added to the references of a content, and to the deletion of the artifacts of a group.
- **Fields that can be missing:** `causes` in the 400 and 409 responses, `groupId` and `artifactId` of the branches, `owner` and `modifiedBy` of the artifacts and groups found by a search. They are no longer required.
- **`compatibilityGroup`:** it can be null.
- **Parameters of the contract rules:** their values can have any type, not only strings.

Three differences remain:

- An artifact created without a first version needs `artifactType`, otherwise the API answers 400. OpenAPI 3.0 cannot describe this condition.
- The API answers 404 to the query parameters with an invalid type. This comes from its framework, so it is not described.
- The responses 401 and 403 are kept, although the API never returns them without authentication.

### Differences in the Swagger 2.0 files

- The response of `GET /apis/registry/v3/admin/export` has one schema for its two media types (ZIP and JSON), since Swagger 2.0 allows only one.
- In the corrected specification, `nullable` becomes `x-nullable`, since Swagger 2.0 does not support it.

## Known behavior

These behaviors come from the original API, and RESTgym keeps them:

- Eight operations under `/well-known` answer 500 to every valid request, because of a null pointer in the API.
- A tool can make the registry read-only, by setting the property `apicurio.storage.read-only.enabled`. Every write then answers 409 until the property is set back to `false`.
- With a compatibility rule, the API tries to download the remote `$ref` URLs of OpenAPI artifacts. RESTgym runs have no internet access, so these requests answer 500.

## Changes since RESTgym 2

This API is new in RESTgym 3: it was not in the previous versions.
