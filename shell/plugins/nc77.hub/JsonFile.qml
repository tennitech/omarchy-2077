// A small JSON settings file that may not exist yet, kept current both ways.
// FileView only watches a file that exists, so the directory is made if it
// is missing and watched as well (FolderListModel): the file is read again
// when it appears or goes. Writes go in place, keeping the file the watches
// are on; a write while one is running waits for it, and a read that catches
// a write half done is let go.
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
    flush()
  }

  // Reads the file again, after something that may have replaced it.
  function reload() {
    file.reload()
  }

  // Changes some keys and keeps the rest.
  function update(change) {
    write(Object.assign({}, content, change))
  }

  function flush() {
    if (pending === null || writer.running) return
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
    // A write in place empties the file before it fills it: a read that
    // finds it empty or cut short keeps what it had, and the write's own end
    // reads it again.
    onLoaded: {
      const text = file.text()
      if (!text || !text.trim()) return
      try {
        const read = JSON.parse(text)
        if (read && typeof read === "object") root.content = read
      } catch (e) {
        return
      }
    }
    onLoadFailed: root.content = ({})
    onFileChanged: file.reload()
  }

  Process {
    id: writer

    onExited: {
      root.written()
      Qt.callLater(file.reload)
    }
    // A write asked for while this one ran goes now. Not from onExited: the
    // process still reports running while it signals its exit.
    onRunningChanged: if (!running) root.flush()
  }
}
