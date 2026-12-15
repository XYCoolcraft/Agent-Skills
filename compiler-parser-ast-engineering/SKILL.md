---
name: compiler-parser-ast-engineering
title: Compilers, Parsers, DSLs & AST Engineering
category: code
weight: 3
summary: Membangun lexer, recursive-descent/Pratt parser, AST bersih, type checker, error recovery dengan diagnostic spans, dan transpiler/DSL.
triggers: buat compiler, parser ast, pratt parser, recursive descent, buat dsl, lexer tokenizer, transpiler, interpreter
---

# Compilers, Parsers, DSLs & AST Engineering

Jangan pernah mencoba mem-parse bahasa bersarang (ekspresi matematika, HTML, SQL, DSL query, kode pemrograman) menggunakan satu regex raksasa—bangun pipeline terstruktur: **Lexer → Parser (AST) → Semantic/Type Check → Evaluator/Codegen**.

## 1. Lexer & Diagnostic Spans (Kunci Pesan Error Bagus)
- Setiap `Token` dan node `AST` wajib membawa `Span { startOffset, endOffset, line, col }` sejak awal. Dengan span, pesan error bisa menunjuk garis bawah tepat di karakter yang salah (gaya Rust/Elm/TypeScript), bukan sekadar *"Syntax Error"*.
- Tangani edge case lexer secara bersih: Unicode/UTF-8, escape string, komentar bersarang/baris, angka desimal/scientific, dan EOF tanpa infinite loop.

## 2. Parsing Modern: Recursive Descent + Pratt Parsing
- Untuk statement/deklarasi, gunakan **Recursive Descent** yang mudah dibaca, mudah di-debug, dan memberi pesan error kontekstual paling baik.
- Untuk ekspresi beroperator banyak (`+`, `*`, `^`, unary `-`, ternary `?:`, function call `f(x)`, indexing `a[i]`), gunakan **Pratt Parsing (Top-Down Operator Precedence)**—ringkas (~80 baris), menangani precedensi & asosiatif kiri/kanan dengan elegan tanpa masalah *left recursion*.
- **Error Recovery (Synchronization)**: Jangan berhenti pada error pertama; sinkronkan ke batas token aman (`;`, `}`, newline) agar bisa melaporkan beberapa error sekaligus dalam satu kali jalan.

## 3. Semantic Analysis & Testing
- Pisahkan pass analisis (name resolution / symbol table bersarang, type checking, constant folding) dari codegen/interpretasi.
- Uji parser secara ketat menggunakan **Snapshot / Golden Tests** (input → S-expression/JSON AST) + **Round-trip / Fuzz Tests** (input acak tidak pernah boleh membuat parser hang atau crash/panic!).

## 4. Standar Output
- Berikan implementasi Lexer + Pratt/Recursive-Descent Parser + AST + Diagnostic Formatter yang modular, tanpa dependensi berat, dan langsung dapat dijalankan & diuji.
