# Voice clips for the pipeline test

Synthetic voices, so no real person is recorded. `test_pipeline.py` puts each under a 22-second test video.

```sh
espeak-ng -v en-us -s 140 -w a.wav "Hi, this is my video. My two words are piano and cactus. I like music and long walks."
espeak-ng -v en-us -s 140 -w b.wav "Hi, this is my video. I like music, good food and long walks by the sea."
ffmpeg -i a.wav -ac 1 -c:a libopus -b:a 24k says_piano_cactus.ogg
ffmpeg -i b.wav -ac 1 -c:a libopus -b:a 24k says_no_words.ogg
```
