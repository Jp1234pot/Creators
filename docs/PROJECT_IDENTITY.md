# Creators Project Identity

## Project

**Name:** Creators  
**Repository:** `Jp1234pot/Creators`  
**Primary game project:** PROJECT: ROOM ZERO  
**Primary development environment:** RuStudio (Rustudio in project discussions)  
**Repository visibility:** Private

## Purpose

Creators is an AI-assisted development environment and project-intelligence system intended to support the design, implementation, testing, and maintenance of PROJECT: ROOM ZERO.

Creators is the development tool. ROOM ZERO is the game being developed with it. They are related projects, but they are not interchangeable.

## Intended capabilities

- Project-aware conversational assistance.
- Retrieval of authoritative design and engineering documentation.
- Read-only inspection of the connected RuStudio environment.
- Luau analysis, generation, and debugging assistance.
- Controlled, reviewable project modifications.
- Test execution and evidence-based verification.
- Persistent records of decisions, unresolved questions, and implementation status.

## Design principles

1. **Separate specification from implementation.** A design requirement is not evidence that a feature exists.
2. **Ground claims in evidence.** Distinguish documented intent, observed source, runtime-tested behavior, and unverified assumptions.
3. **Least privilege.** Grant only the access required for a task.
4. **Human authorization for consequential actions.** File edits, instance mutations, and runtime operations require explicit approval until a narrower policy is deliberately established.
5. **Provider independence.** Project knowledge must remain portable across model providers and model changes.
6. **No fabricated verification.** Never claim a test ran, a feature works, or a performance target was met without evidence.

## Current status

This repository is at its foundation stage. The documents in this initial branch record the supplied game concept and proposed development-tool architecture. They do not claim that the Creators backend, OpenAI integration, or RuStudio MCP integration has been implemented.
