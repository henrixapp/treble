Always use `rm -rf web/{dist,node_modules}` to clean up after building.
Always build or use a LSP to verify that a implementation stage is working.
Always use nix to run python scripts.
Do not update npm's build command in package.json with out explicit authorization.
Never copy the service.proto, it is a single source of thruth
After a complete implementation always suggest a git commit message.
Make sure to not repeat data in service.proto.
To compile the protobuf use npm run proto (web) or the default.nix  script will handle this
For code analysis and searching you can use ripgrep
Do not use real player names
