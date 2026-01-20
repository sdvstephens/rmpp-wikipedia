import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    color: "#ffffff"
    
    signal close
    
    property string baseUrl: "http://localhost:8080"
    property string zimName: "wikipedia_en_simple_all_nopic_2025-11"
    property string currentArticle: ""
    property string articleHtml: ""
    property var searchResults: []
    property var history: []
    property int historyIndex: -1
    property string currentView: "home"  // "home", "results", "article"
    property bool loading: false
    property bool navigatingHistory: false  // Flag to prevent history modification
    
    function unloading() {}
    
    // Search for articles
    function search(query) {
        if (query.length < 2) return;
        loading = true;
        
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                loading = false;
                if (xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText);
                        // OpenSearch format: [query, [suggestions], [descriptions], [urls]]
                        searchResults = data[1] || [];
                        if (searchResults.length > 0) {
                            currentView = "results";
                        }
                    } catch (e) {
                        console.log("Search parse error:", e);
                    }
                }
            }
        };
        // kiwix-serve suggest endpoint
        var url = baseUrl + "/" + zimName + "/suggest?term=" + encodeURIComponent(query);
        xhr.open("GET", url);
        xhr.send();
    }
    
    // Load an article by title
    function loadArticle(title) {
        loading = true;
        currentArticle = title;
        
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                loading = false;
                if (xhr.status === 200) {
                    var html = xhr.responseText;
                    articleHtml = processHtml(html);
                    
                    // Only add to history if not navigating via back/forward
                    if (!navigatingHistory) {
                        if (historyIndex < history.length - 1) {
                            history = history.slice(0, historyIndex + 1);
                        }
                        history.push(title);
                        historyIndex = history.length - 1;
                    }
                    navigatingHistory = false;
                    
                    currentView = "article";
                    articleFlickable.contentY = 0;
                }
            }
        };
        var url = baseUrl + "/" + zimName + "/A/" + encodeURIComponent(title);
        xhr.open("GET", url);
        xhr.send();
    }
    
    // Process HTML for RichText display
    function processHtml(html) {
        // Extract body content
        var bodyMatch = html.match(/<body[^>]*>([\s\S]*)<\/body>/i);
        var content = bodyMatch ? bodyMatch[1] : html;
        
        // Remove scripts, styles, nav elements
        content = content.replace(/<script[\s\S]*?<\/script>/gi, "");
        content = content.replace(/<style[\s\S]*?<\/style>/gi, "");
        content = content.replace(/<img[^>]*>/gi, "[image]");
        content = content.replace(/<nav[\s\S]*?<\/nav>/gi, "");
        content = content.replace(/<aside[\s\S]*?<\/aside>/gi, "");
        content = content.replace(/<footer[\s\S]*?<\/footer>/gi, "");
        content = content.replace(/<header[\s\S]*?<\/header>/gi, "");
        
        // Remove class/id/style attributes but keep href
        content = content.replace(/ class="[^"]*"/gi, "");
        content = content.replace(/ id="[^"]*"/gi, "");
        content = content.replace(/ style="[^"]*"/gi, "");
        content = content.replace(/ data-[^=]*="[^"]*"/gi, "");
        
        // Clean up excessive whitespace
        content = content.replace(/\n\s*\n/g, "\n");
        
        return content;
    }
    
    function goBack() {
        if (historyIndex > 0) {
            historyIndex--;
            navigatingHistory = true;
            loadArticle(history[historyIndex]);
        }
    }
    
    function goForward() {
        if (historyIndex < history.length - 1) {
            historyIndex++;
            navigatingHistory = true;
            loadArticle(history[historyIndex]);
        }
    }
    
    function goHome() {
        currentView = "home";
        searchInput.text = "";
        searchResults = [];
    }
    
    // Header bar
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 60
        color: "#f5f5f5"
        z: 10
        
        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8
            
            // Back button
            Rectangle {
                width: 44
                height: 44
                color: backMouse.pressed ? "#ddd" : "transparent"
                radius: 4
                visible: currentView !== "home"
                
                Text {
                    anchors.centerIn: parent
                    text: "←"
                    font.pixelSize: 24
                    color: historyIndex > 0 ? "#333" : "#ccc"
                }
                MouseArea {
                    id: backMouse
                    anchors.fill: parent
                    onClicked: goBack()
                }
            }
            
            // Home button
            Rectangle {
                width: 44
                height: 44
                color: homeMouse.pressed ? "#ddd" : "transparent"
                radius: 4
                visible: currentView !== "home"
                
                Text {
                    anchors.centerIn: parent
                    text: "⌂"
                    font.pixelSize: 22
                    color: "#333"
                }
                MouseArea {
                    id: homeMouse
                    anchors.fill: parent
                    onClicked: goHome()
                }
            }
            
            // Search input
            Rectangle {
                Layout.fillWidth: true
                height: 44
                color: "#fff"
                border.color: "#ccc"
                border.width: 1
                radius: 4
                
                TextInput {
                    id: searchInput
                    anchors.fill: parent
                    anchors.margins: 10
                    font.pixelSize: 18
                    clip: true
                    
                    Text {
                        anchors.fill: parent
                        text: "Search Wikipedia..."
                        color: "#999"
                        font.pixelSize: 18
                        visible: !searchInput.text && !searchInput.activeFocus
                    }
                    
                    onTextChanged: {
                        searchTimer.restart();
                    }
                    
                    Keys.onReturnPressed: {
                        if (searchResults.length > 0) {
                            loadArticle(searchResults[0]);
                        }
                    }
                }
            }
            
            // Close button
            Rectangle {
                width: 44
                height: 44
                color: closeMouse.pressed ? "#ddd" : "transparent"
                radius: 4
                
                Text {
                    anchors.centerIn: parent
                    text: "✕"
                    font.pixelSize: 20
                    color: "#333"
                }
                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    onClicked: root.close()
                }
            }
        }
    }
    
    // Search debounce timer
    Timer {
        id: searchTimer
        interval: 300
        onTriggered: search(searchInput.text)
    }
    
    // Loading indicator
    Rectangle {
        anchors.centerIn: parent
        width: 100
        height: 100
        color: "#f0f0f0"
        radius: 8
        visible: loading
        z: 20
        
        Text {
            anchors.centerIn: parent
            text: "Loading..."
            font.pixelSize: 14
            color: "#666"
        }
    }
    
    // Main content area
    Item {
        id: contentArea
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        
        // Home view
        Column {
            anchors.centerIn: parent
            spacing: 20
            visible: currentView === "home"
            
            Text {
                text: "Wikipedia"
                font.pixelSize: 48
                font.bold: true
                color: "#333"
                anchors.horizontalCenter: parent.horizontalCenter
            }
            
            Text {
                text: "The Free Encyclopedia"
                font.pixelSize: 18
                color: "#666"
                anchors.horizontalCenter: parent.horizontalCenter
            }
            
            Text {
                text: "Type in the search bar above to find articles"
                font.pixelSize: 14
                color: "#999"
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
        
        // Search results view
        ListView {
            id: resultsView
            anchors.fill: parent
            anchors.margins: 16
            visible: currentView === "results"
            model: searchResults
            spacing: 2
            clip: true
            
            delegate: Rectangle {
                width: resultsView.width
                height: 50
                color: resultMouse.pressed ? "#e0e0e0" : (index % 2 ? "#f8f8f8" : "#fff")
                
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.pixelSize: 16
                    color: "#333"
                    elide: Text.ElideRight
                    width: parent.width - 24
                }
                
                MouseArea {
                    id: resultMouse
                    anchors.fill: parent
                    onClicked: loadArticle(modelData)
                }
            }
        }
        
        // Article view container (Flickable + fixed scroll indicator)
        Item {
            anchors.fill: parent
            anchors.margins: 16
            visible: currentView === "article"
            
            Flickable {
                id: articleFlickable
                anchors.left: parent.left
                anchors.right: scrollIndicator.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.rightMargin: 4
                contentWidth: width
                contentHeight: articleText.height + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                
                Text {
                    id: articleText
                    width: articleFlickable.width
                    text: articleHtml
                    textFormat: Text.RichText
                    wrapMode: Text.Wrap
                    font.pixelSize: 16
                    lineHeight: 1.4
                    color: "#222"
                    
                    onLinkActivated: function(link) {
                        // Handle internal wiki links
                        if (link.startsWith("./")) {
                            var articleName = link.substring(2);
                            loadArticle(decodeURIComponent(articleName));
                        } else if (link.startsWith("../A/")) {
                            var articleName = link.substring(5);
                            loadArticle(decodeURIComponent(articleName));
                        } else if (link.indexOf("/A/") !== -1) {
                            // Handle absolute paths like /zimname/A/Article
                            var idx = link.lastIndexOf("/A/");
                            var articleName = link.substring(idx + 3);
                            loadArticle(decodeURIComponent(articleName));
                        }
                    }
                }
            }
            
            // Scroll indicator - OUTSIDE Flickable so it stays fixed
            Rectangle {
                id: scrollIndicator
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 6
                color: "#e0e0e0"
                visible: articleFlickable.contentHeight > articleFlickable.height
                
                Rectangle {
                    id: scrollHandle
                    width: parent.width
                    height: Math.max(30, parent.height * (articleFlickable.height / articleFlickable.contentHeight))
                    y: articleFlickable.contentHeight > articleFlickable.height 
                       ? (parent.height - height) * (articleFlickable.contentY / (articleFlickable.contentHeight - articleFlickable.height))
                       : 0
                    color: "#999"
                    radius: 3
                }
            }
        }
    }
}
