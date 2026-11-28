// A small JSON settings file that may not exist yet, kept current both ways.
// FileView only watches a file that exists, so the directory is made if it
// is missing and watched as well (FolderListModel): the file is read again
// when it appears or goes. Writes go in place, keeping the file the watches
// are on; a write while one is running waits for it.
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell.Io

Item {
  id: root

  property string path: ""
  // The file's object; {} while it is missing or unreadable.
  property var content: ({})
  property var pending: null

  readonly property string dir: path.replace(/\/[^\/]*$/, "")
  readonly property string name: path.replace(/^.*\//, "")

  // Writes the object (the whole file); content takes it at once.
  function write(object) {
    content = object
    pending = JSON.stringify(object, null, 2) + "\n"
    if (!writer.running) flush()
  }

  // Changes some keys and keeps the rest.
  function update(change) {
    var next = {}
    for (var k in content) next[k] = content[k]
    for (var c in change) next[c] = change[c]
    write(next)
  }

  function flush() {
    if (pending === null) return
    writer.command = ["sh", "-c", "mkdir -p \"$(dirname \"$2\")\" && printf %s \"$1\" > \"$2\"", "sh", pending, path]
    pending = null
    writer.running = true
  }

  // Emitted after a write has reached the disk.
  signal written()

  Process {
    id: maker

    running: root.dir !== ""
    command: ["mkdir", "-p", root.dir]
    onExited: listing.folder = "file://" + root.dir
  }

  FolderListModel {
    id: listing

    nameFilters: [root.name]
    showDirs: false
    showHidden: true
    onCountChanged: file.reload()
  }

  FileView {
    id: file

    path: root.path
    watchChanges: true
    printErrors: false
    onLoaded: {
      var read = {}
      try {
        read = JSON.parse(file.text() || "{}") || {}
      } catch (e) {
        read = {}
      }
      root.content = read
    }
    onLoadFailed: root.content = ({})
    onFileChanged: file.reload()
  }

  Process {
    id: writer

    onExited: {
      root.written()
      root.flush()
    }
  }
}
