var Hike = require('hike'),
    Resource = require('sprockets-chain').Resource,
    hike = new Hike();

hike.appendPaths(['app/assets/javascripts', 'vendor/assets/javascripts']);
hike.appendExtensions(['.js', '.coffee', '.litcoffee']);

// SprocketsChain.Resource expects the collection API from Hike 0.1.
var trail = {
  find: hike.find.bind(hike),
  entries: hike.entries.bind(hike),
  paths: { toArray: function() { return hike.paths; } },
  extensions: { toArray: function() { return hike.extensions; } }
};

module.exports = new Resource('application.js', trail).depChain();
