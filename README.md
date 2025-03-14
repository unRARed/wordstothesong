Words to the Song
============

Depends heavily on the following libraries:

[Whisper.cpp](https://github.com/ggerganov/whisper.cpp)
-------------------------------------------------------

#### Clone the repository

`cd ./scripts && git clone git@github.com:ggerganov/whisper.cpp.git`

#### Setup Python 11 and Deps

```
pyenv install 3.11
pyenv global 3.11
pip install ane_transformers
pip install openai-whisper
pip install coremltools
```

### Generate the CoreML Model

`./models/generate-coreml-model.sh medium.en`

#### Download the Medium EN Model

`./models/download-ggml-model.sh medium.en`

[ytdl-mp3](https://github.com/joshunrau/ytdl-mp3)
-------------------------------------------------

#### Clone the repository

`cd ./scripts && git clone git@github.com:joshunrau/ytdl-mp3.git`

#### Install the Global NPM Package

`npm install -g ytdl-mp3`
