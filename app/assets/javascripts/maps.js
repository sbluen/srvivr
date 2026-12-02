var SrvivrMap = (function(){
  var map;
  var selfMarker;
  var relocationMarker;
  var relocationMarkerVisible = false;
  var routeLayer;
  var routeStatus;
  var routeRequest = 0;
  var relocationIcon = L.divIcon({
    className: 'map-relocation-marker',
    html: '',
    iconSize: [18, 18],
    iconAnchor: [9, 9]
  });

  function initialize(options) {
    map = L.map('map_canvas').setView([options.lat, options.lng], options.zoom);

    var openStreetMapLayer = L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      maxZoom: 19,
      attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
    }).addTo(map);

    var heatmapUrl = window.location.protocol + '//' + window.location.hostname +
      ':3001/heatmap?zoom={z}&x={x}&y={y}';
    var heatmapLayer = L.tileLayer(heatmapUrl, {
      opacity: 0.65
    }).addTo(map);

    L.control.layers({
      'OpenStreetMap': openStreetMapLayer
    }, {
      'Heatmap': heatmapLayer
    }).addTo(map);

    selfMarker = L.marker([options.lat, options.lng], {
      draggable: true
    }).addTo(map);

    relocationMarker = L.marker([options.lat, options.lng], {
      draggable: true,
      icon: relocationIcon
    });

    selfMarker.on('dragend', function() {
      saveLocation();
      calculateRoute();
    });

    relocationMarker.on('dragend', calculateRoute);

    addMapControl('Home', 'Return to your location.', function() {
      map.panTo(selfMarker.getLatLng());
    });

    addMapControl('Relocate', 'Drop a relocation marker.', function() {
      relocationMarker.setLatLng(map.getCenter()).addTo(map);
      relocationMarkerVisible = true;
      calculateRoute();
    });

    addRouteStatus();

    if (navigator.geolocation) {
      navigator.geolocation.getCurrentPosition(function(position) {
        var location = [position.coords.latitude, position.coords.longitude];
        selfMarker.setLatLng(location);
        map.setView(location);
      });
    }
  }

  function saveLocation() {
    var position = selfMarker.getLatLng();
    $.ajax({
      type: 'POST',
      url: '/profiles/updatelocation',
      data: {lat: position.lat, lng: position.lng}
    });
  }

  function calculateRoute() {
    if (!relocationMarkerVisible) {
      return;
    }

    routeRequest += 1;
    var requestId = routeRequest;
    var start = selfMarker.getLatLng();
    var end = relocationMarker.getLatLng();
    var coordinates = start.lng + ',' + start.lat + ';' + end.lng + ',' + end.lat;

    if (routeLayer) {
      map.removeLayer(routeLayer);
      routeLayer = null;
    }
    setRouteStatus('Finding walking route...');

    $.ajax({
      url: 'https://routing.openstreetmap.de/routed-foot/route/v1/driving/' + coordinates,
      data: {
        overview: 'full',
        geometries: 'geojson',
        steps: false
      },
      dataType: 'json'
    }).done(function(response) {
      if (requestId !== routeRequest) {
        return;
      }

      if (!response || response.code !== 'Ok' || !response.routes || !response.routes.length) {
        setRouteStatus('No walking route found.');
        return;
      }

      routeLayer = L.geoJSON(response.routes[0].geometry, {
        style: {
          color: '#2864b4',
          opacity: 0.85,
          weight: 5
        }
      }).addTo(map);
      map.fitBounds(routeLayer.getBounds(), {padding: [20, 20]});
      setRouteStatus('');
    }).fail(function() {
      if (requestId === routeRequest) {
        setRouteStatus('Walking directions are unavailable right now.');
      }
    });
  }

  function addRouteStatus() {
    var control = L.control({position: 'bottomleft'});
    control.onAdd = function() {
      routeStatus = L.DomUtil.create('div', 'map-route-status');
      routeStatus.setAttribute('role', 'status');
      routeStatus.setAttribute('aria-live', 'polite');
      routeStatus.style.display = 'none';
      return routeStatus;
    };
    control.addTo(map);
  }

  function setRouteStatus(message) {
    routeStatus.textContent = message;
    routeStatus.style.display = message ? 'block' : 'none';
  }

  function addMapControl(name, description, onClick) {
    var control = L.control({position: 'topright'});
    control.onAdd = function() {
      var container = L.DomUtil.create('div', 'map-control-container');
      var button = L.DomUtil.create('button', 'map-control-button', container);
      button.type = 'button';
      button.title = description;
      button.textContent = name;
      L.DomEvent.disableClickPropagation(container);
      L.DomEvent.on(button, 'click', onClick);
      return container;
    };
    control.addTo(map);
  }

  return {
    initialize: initialize
  };
}());