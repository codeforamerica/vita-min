export default function documentSort() {
  document.querySelectorAll('.document-folder').forEach(function(folder) {
    var headers = folder.querySelectorAll('th[data-sort-column]');
    headers.forEach(function(header) {
      header.addEventListener('click', function() {
        var column = header.getAttribute('data-sort-column');
        var tbody = folder.querySelector('tbody');
        if (!tbody) return;

        var currentOrder = header.getAttribute('data-sort-order');
        var newOrder = currentOrder === 'asc' ? 'desc' : 'asc';

        folder.querySelectorAll('th[data-sort-column]').forEach(function(th) {
          th.removeAttribute('data-sort-order');
          var arrow = th.querySelector('.sort-arrow');
          if (arrow) arrow.src = arrow.src.replace(/arrow_(up|down)\.svg/, 'arrow_stacked.svg');
        });

        header.setAttribute('data-sort-order', newOrder);
        var arrow = header.querySelector('.sort-arrow');
        if (arrow) {
          var replacement = newOrder === 'asc' ? 'arrow_up.svg' : 'arrow_down.svg';
          arrow.src = arrow.src.replace('arrow_stacked.svg', replacement);
        }

        var rows = Array.prototype.slice.call(tbody.querySelectorAll('tr'));
        rows.sort(function(a, b) {
          var aCell = a.querySelector('td[data-sort-column="' + column + '"]');
          var bCell = b.querySelector('td[data-sort-column="' + column + '"]');
          if (!aCell || !bCell) return 0;

          var aVal = (aCell.getAttribute('data-sort-value') || aCell.textContent).trim().toLowerCase();
          var bVal = (bCell.getAttribute('data-sort-value') || bCell.textContent).trim().toLowerCase();

          var comparison = aVal.localeCompare(bVal);
          return newOrder === 'desc' ? -comparison : comparison;
        });

        rows.forEach(function(row) {
          tbody.appendChild(row);
        });
      });
    });
  });
}
