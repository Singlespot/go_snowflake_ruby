# Graph Report - go_snowflake_ruby  (2026-12-11)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 170 nodes · 223 edges · 19 communities (11 shown, 8 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 16 edges (avg confidence: 0.82)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `62ed74a2`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Go C Bridge Layer
- Ruby Query Fetcher
- Go Connection Management
- Ruby Executor & Signals
- Ruby Integration Tests
- Ruby Database API
- Go Cursor & Fetching
- Project Documentation
- Ruby Base Executor
- Ruby Error Definitions
- Ruby Async Executor
- Go Async Execution
- Version Definition
- Docker Compose Config
- RuboCop Config

## God Nodes (most connected - your core abstractions)
1. `GoSnowflake::Fetcher` - 12 edges
2. `TestGoSnowflakeRubyDatabase` - 11 edges
3. `GoSnowflakeRuby::Database` - 10 edges
4. `GoSnowflake::Executor` - 9 edges
5. `GoSnowflake::SignalHandler` - 7 edges
6. `ConvertArgs()` - 7 edges
7. `Fetch()` - 7 edges
8. `openDbWithPrivateKey()` - 7 edges
9. `GoSnowflake::AsyncExecutor` - 6 edges
10. `GoSnowflake::BaseExecutor` - 6 edges

## Surprising Connections (you probably didn't know these)
- `ExecuteAsyncQuery()` --calls--> `GetDb()`  [INFERRED]
  ext/go_snowflake/database/async.go → ext/go_snowflake/database/global.go
- `Fetch()` --calls--> `GetDb()`  [INFERRED]
  ext/go_snowflake/database/fetch.go → ext/go_snowflake/database/global.go
- `README` --conceptually_related_to--> `Changelog`  [INFERRED]
  README.md → CHANGELOG.md
- `Fetch()` --calls--> `AllocateColumnMemory()`  [INFERRED]
  ext/go_snowflake/go_snowflake.go → ext/go_snowflake/arguments_binding.go
- `AsyncExecute()` --calls--> `ConvertArgs()`  [INFERRED]
  ext/go_snowflake/go_snowflake.go → ext/go_snowflake/arguments_binding.go

## Import Cycles
- None detected.

## Communities (19 total, 8 thin omitted)

### Community 0 - "Go C Bridge Layer"
Cohesion: 0.18
Nodes (15): AllocateColumnMemory(), columnTypeToJSON(), ConvertArgs(), convertToCharArray(), SetColumnNamesAndTypes(), AsyncExecute(), CloseConnection(), cStringFromError() (+7 more)

### Community 1 - "Ruby Query Fetcher"
Cohesion: 0.10
Nodes (7): GoSnowflake, GoSnowflake::AsyncExecutor, connect(), GoSnowflakeRuby, GoSnowflakeRuby::ConnectionError, GoSnowflakeRuby::Database, GoSnowflakeRuby::Error

### Community 2 - "Go Connection Management"
Cohesion: 0.14
Nodes (3): ArgumentBuilder, GoSnowflake, GoSnowflake::Fetcher

### Community 3 - "Ruby Executor & Signals"
Cohesion: 0.21
Nodes (10): ExecuteResult, Close(), Init(), loadPrivateKeyFromFile(), openDbDefault(), openDbWithPrivateKey(), Ping(), Execute() (+2 more)

### Community 4 - "Ruby Integration Tests"
Cohesion: 0.12
Nodes (4): GoSnowflake, GoSnowflake::Executor, GoSnowflake, GoSnowflake::SignalHandler

### Community 5 - "Ruby Database API"
Cohesion: 0.15
Nodes (4): TestConnectionStringEnv, TestGoSnowflakeRubyConnection, TestGoSnowflakeRubyDatabase, TestGoSnowflakeRubyGem

### Community 6 - "Go Cursor & Fetching"
Cohesion: 0.22
Nodes (7): Cursor, CloseCursor(), Fetch(), FetchNextRow(), formatValue(), GetColumnTypes(), newCursor()

### Community 7 - "Project Documentation"
Cohesion: 0.29
Nodes (8): Changelog, Code of Conduct, Contributor Covenant, GoSnowflakeRuby Module, GoSnowflakeRuby::Driver, MIT License, Mozilla Code of Conduct Enforcement Ladder, README

### Community 9 - "Ruby Error Definitions"
Cohesion: 0.33
Nodes (4): GoSnowflake, GoSnowflake::ConnectionError, GoSnowflake::Error, GoSnowflake::QueryError

### Community 10 - "Ruby Async Executor"
Cohesion: 0.40
Nodes (6): go_snowflake_ruby CLAUDE.md, CONTEXT.md (tech-context index), go_snowflake_ruby, SessionStart hook load-shared-context.sh, Snowflake Go driver, tech-context repo

### Community 11 - "Go Async Execution"
Cohesion: 0.60
Nodes (3): ExecuteAsyncResult, convertArgsToNamedValues(), ExecuteAsyncQuery()

## Knowledge Gaps
- **7 isolated node(s):** `MIT License`, `Snowflake Go driver`, `Docker Compose Configuration`, `RuboCop Configuration`, `Changelog` (+2 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 65 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `GoSnowflakeRuby::Database` connect `Ruby Query Fetcher` to `Ruby Database API`?**
  _High betweenness centrality (0.124) - this node is a cross-community bridge._
- **What connects `MIT License`, `Snowflake Go driver`, `Docker Compose Configuration` to the rest of the system?**
  _7 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Ruby Query Fetcher` be split into smaller, more focused modules?**
  _Cohesion score 0.1038961038961039 - nodes in this community are weakly interconnected._
- **Why does `GoSnowflake::Executor` connect `Ruby Integration Tests` to `Ruby Query Fetcher`, `Go Connection Management`?**
  _High betweenness centrality (0.087) - this node is a cross-community bridge._
- **Should `Go Connection Management` be split into smaller, more focused modules?**
  _Cohesion score 0.14035087719298245 - nodes in this community are weakly interconnected._
- **Why does `GetDb()` connect `Ruby Executor & Signals` to `Go Async Execution`, `Go Cursor & Fetching`?**
  _High betweenness centrality (0.064) - this node is a cross-community bridge._
- **Should `Ruby Integration Tests` be split into smaller, more focused modules?**
  _Cohesion score 0.11764705882352941 - nodes in this community are weakly interconnected._