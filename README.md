# Chat Analyzer UI

[![CI](https://github.com/xeland314/chat_analyzer_ui/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/xeland314/chat_analyzer_ui/actions/workflows/ci.yml)

A cross-platform Flutter application to import, parse, and analyze chat logs (like those from WhatsApp), providing detailed statistics and visualizations about participants' interactions, sentiments, and communication patterns.

## Key Features

### 1. Data Input & Compatibility

- **Cross-Platform:** Fully functional on Android, iOS, Linux, Windows, macOS, and Web.
- **Flexible Import:** Load chat history using:
    - **Native Formats:** Support for `.txt` files and **`.zip` archives** (automatically extracts the first `.txt` file found).
    - **File Picker:** Select the file from your device's storage.
    - **Drag-and-Drop:** Drag the file directly onto the app window (on desktop platforms).
    - **Share Intent:** Open chat files directly from other apps (e.g., WhatsApp) on mobile.
- **Advanced Parsing:** The app intelligently parses the chat file to identify:
    - Messages, authors, dates, and times.
    - Emojis and links.
    - System messages (e.g., "User joined the group").

### 2. Core Analysis Metrics

- **General Statistics (per user):**
    - **Message & Word Count:** Total messages and words sent.
    - **Emoji & Link Count:** Total emojis and links shared.
    - **Word Cloud:** A visual representation of the most frequently used words, with advanced filtering of common "stopwords" in both English and Spanish.
    - **Emoji Frequency:** A list of the most used emojis.
- **Temporal Analysis:**
    - **Activity Heatmap:** A GitHub-style calendar heatmap visualizing message frequency throughout the year.
    - **Hourly Activity:** A bar chart showing the most active hours of the day for sending messages.
- **Sentiment Analysis:**
    - **Message-level Sentiment:** Positive, negative, neutral or "no signal" (no known emotional word), from a Spanish and English dictionary that handles negation, intensifiers, laughs and emojis. It does not detect irony.
    - **Sentiment Heatmap:** A calendar view showing the average sentiment for each day, colored from red (negative) to green (positive).
- **Writing Style:** Intensity, questions, mix of positive and negative, words per message and variety of vocabulary for each participant.

### 3. Interaction & Social Network Analysis

- **Conversation Detection:** The app estimates from the chat itself the pause that separates one conversation from the next.
- **Interaction Metrics:**
    - **Conversation Starters & Enders:** See who tends to initiate and conclude conversations.
    - **Typical Response Time:** The median time each participant takes to reply.
    - **Reply Rate:** How often each participant's turns get a reply.
    - **Participation Equity:** How evenly messages, words and conversation starts are shared.

The formulas are checked with the Lean 4 proofs in [`formal/`](formal/README.md), which also lists what they do not prove.

### 4. Visualizations & Export

- **Interactive Charts:** Most metrics are presented using clear, interactive charts and graphs from the `fl_chart` library.
- **Graph Visualizer:** A visual representation of the interaction network using the `flutter_force_directed_graph` library.
- **Export:** Share or save the results as an image, or as data (CSV, JSON, YAML and other formats).

## Tech Stack

- **Framework**: Flutter
- **Language**: Dart
- **Dependencies**:
    - **UI & Charting**: `fl_chart`, `flutter_heatmap_calendar`
    - **File Handling**: `file_picker`, `desktop_drop`, `receive_sharing_intent`
    - **Analysis**: `dart_sentiment`, `flutter_force_directed_graph`

## Why there is no Rust parser anymore

Earlier versions included a chat parser in Rust, called through FFI. It was removed in favour of a single parser in Dart:

- **The app did not use it.** Only the benchmarks loaded it, yet its libraries added 6.6 MB to every APK.
- **It gave wrong results.** It shifted message times by the time zone and lost the order of messages sent within the same minute.
- **An optimized version was not worth it.** A partial prototype that read the chat and calculated the sentiment took 0.36 s, against 0.94 s for the Dart code of that moment, with 100,000 generated messages. Only 33 ms were spent in Rust: the rest went into copying the text and creating the Dart objects, which is needed either way. Those messages and steps are not the ones in the table below, so the figures cannot be compared with it.

Full analysis of 100,000 generated messages (reading, sentiment and all the statistics), compiled to native code on a desktop computer (i7-13620H), median of 3 runs:

| Version | Varied vocabulary | Few repeated texts, many emojis |
| --- | --- | --- |
| Previous Dart parser | 4.2 s | 5.7 s |
| Rust parser, as it was released | 3.5 s | 4.8 s |
| Current Dart parser | 1.8 s | 1.9 s |

Most of the time was not in the parser but in the emoji expression, which now runs only on the stretches of text that may contain emojis. Rust would also need a second implementation to keep in sync and a build for each platform, and it would not help the web version.

It may be worth revisiting if the analysis becomes much heavier. The old code is in the git history, before the commit that removed `extern_libs/rust`.

## Signing the Android release

Release builds are signed with the keystore described in `android/key.properties`, which is not in the repository:

```properties
storeFile=/absolute/path/to/keystore.jks
storePassword=...
keyAlias=...
keyPassword=...
```

Without that file the APK is signed with the debug key, which is only good for local tests.
