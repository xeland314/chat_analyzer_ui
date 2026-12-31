# Chat Analyzer UI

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

## Signing the Android release

Release builds are signed with the keystore described in `android/key.properties`, which is not in the repository:

```properties
storeFile=/absolute/path/to/keystore.jks
storePassword=...
keyAlias=...
keyPassword=...
```

Without that file the APK is signed with the debug key, which is only good for local tests.
