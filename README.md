# Hues

Hues is a color picker for Mac, previously released by my now defunct company [Giant Comet](http://giantcomet.com/hues), now provided as free, open-source app. It is built on top of the system color picker, and adds some extra features like automatically copying the color to the clipboard and seeing different color formats.

The code has been modernized to build and run on current macOS releases (tested with Xcode 27 / macOS 27; deployment target is macOS 14).

![hues screenshot](http://cloud.zachwaugh.com/images/hues-github-screenshot.png)

## Alternatives

Hues is a pretty simple app. If you're looking for something more full-featured, check out these great apps:

- [ColorSnapper](http://www.colorsnapper.com/)
- [Sip](https://itunes.apple.com/us/app/sip/id507257563?mt=12)
- [xScope](http://xscopeapp.com/)

## Building

Either open `Hues.xcodeproj` in Xcode and build the **Hues** scheme, or from a terminal:

```
make        # builds build/Hues.app
make run    # builds and launches it
```

If Xcode tells you the license hasn't been agreed, run this once:

```
sudo xcodebuild -license accept
```

## To Do

Hues hasn't been worked on since late 2011. Besides needing some updating and modernization (in progress), there's plenty other improvements to make:

### Features
- [ ] Rework color formatter and support more formats, including custom formats
- [ ] Add a menubar icon

## 2.0
I had started on a Hues 2.0 that didn't rely on the system color picker, and re-implemented most of the features myself, with some improvements. This was in [beta](http://giantcomet.com/hues/beta/) when I shut the company down. There was a lot of custom code in there for color picking and conversion, and may be useful to some. That code is in the [2.0 branch](https://github.com/zachwaugh/hues/tree/2.0) wh

### Distribution
- [ ] Sign with Developer ID
- [ ] Add Sparkle auto-updating

### Modernization/updating
- [x] Update to ARC (yes, it's that old)

## License

Hues is released under the MIT license

Copyright (c) 2014 Zach Waugh

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
