(function () {
  'use strict';

  // 1. Данные из БД (ДЗ 2, ДЗ 5), перенесённые в массивы JS
  const clients = [
    { id: 1, full_name: 'Анна Белова', phone: '+7-900-000-0001' },
    { id: 2, full_name: 'Борис Орлов', phone: '+7-900-000-0002' },
    { id: 3, full_name: 'Вера Соколова', phone: '+7-900-000-0003' },
    { id: 4, full_name: 'Глеб Морозов', phone: '+7-900-000-0004' },
    { id: 5, full_name: 'Дарья Волкова', phone: '+7-900-000-0005' },
    { id: 6, full_name: 'Егор Лебедев', phone: '+7-900-000-0006' },
    { id: 7, full_name: 'Жанна Новикова', phone: '+7-900-000-0007' },
    { id: 8, full_name: 'Зоя Павлова', phone: '+7-900-000-0008' },
    { id: 9, full_name: 'Иван Соловьёв', phone: '+7-900-000-0009' },
    { id: 10, full_name: 'Кира Васильева', phone: '+7-900-000-0010' },
    { id: 11, full_name: 'Лев Зайцев', phone: '+7-900-000-0011' },
    { id: 12, full_name: 'Мария Козлова', phone: '+7-900-000-0012' },
    { id: 13, full_name: 'Никита Смирнов', phone: '+7-900-000-0013' },
    { id: 14, full_name: 'Ольга Петрова', phone: '+7-900-000-0014' },
    { id: 15, full_name: 'Павел Фёдоров', phone: '+7-900-000-0015' },
    { id: 16, full_name: 'Рита Егорова', phone: '+7-900-000-0016' },
    { id: 17, full_name: 'Семён Титов', phone: '+7-900-000-0017' },
    { id: 18, full_name: 'Татьяна Крылова', phone: '+7-900-000-0018' },
    { id: 19, full_name: 'Ульяна Романова', phone: '+7-900-000-0019' },
    { id: 20, full_name: 'Фёдор Гусев', phone: '+7-900-000-0020' }
  ];

  // 32 экземпляра. № 17, 22, 31 изначально свободны.
  // Заняты по активным броням из seed.sql: 11, 14, 19, 25.
  const copies = [
    { id: 1, film_id: 1, inventory_number: '№ 1', film_title: 'Северный ветер', condition: 'good', status: 'free' },
    { id: 2, film_id: 2, inventory_number: '№ 2', film_title: 'Город на воде', condition: 'good', status: 'free' },
    { id: 3, film_id: 3, inventory_number: '№ 3', film_title: 'Тихая бухта', condition: 'worn', status: 'free' },
    { id: 4, film_id: 4, inventory_number: '№ 4', film_title: 'Ночной рейс', condition: 'good', status: 'free' },
    { id: 5, film_id: 5, inventory_number: '№ 5', film_title: 'Стеклянный дом', condition: 'new', status: 'free' },
    { id: 6, film_id: 6, inventory_number: '№ 6', film_title: 'Пыль и звёзды', condition: 'good', status: 'free' },
    { id: 7, film_id: 7, inventory_number: '№ 7', film_title: 'Летний дождь', condition: 'worn', status: 'free' },
    { id: 8, film_id: 8, inventory_number: '№ 8', film_title: 'Старая мельница', condition: 'good', status: 'free' },
    { id: 9, film_id: 9, inventory_number: '№ 9', film_title: 'Красный горизонт', condition: 'new', status: 'free' },
    { id: 10, film_id: 10, inventory_number: '№ 10', film_title: 'Молчаливый лес', condition: 'damaged', status: 'free' },
    { id: 11, film_id: 11, inventory_number: '№ 11', film_title: 'Письмо из прошлого', condition: 'good', status: 'busy' },
    { id: 12, film_id: 12, inventory_number: '№ 12', film_title: 'Вокзал надежды', condition: 'worn', status: 'free' },
    { id: 13, film_id: 13, inventory_number: '№ 13', film_title: 'Остров ветров', condition: 'good', status: 'free' },
    { id: 14, film_id: 14, inventory_number: '№ 14', film_title: 'Тайна старого парка', condition: 'good', status: 'busy' },
    { id: 15, film_id: 15, inventory_number: '№ 15', film_title: 'Северное сияние', condition: 'new', status: 'free' },
    { id: 16, film_id: 16, inventory_number: '№ 16', film_title: 'Последний сеанс', condition: 'good', status: 'free' },
    { id: 17, film_id: 1, inventory_number: '№ 17', film_title: 'Северный ветер', condition: 'good', status: 'free' },
    { id: 18, film_id: 2, inventory_number: '№ 18', film_title: 'Город на воде', condition: 'worn', status: 'free' },
    { id: 19, film_id: 3, inventory_number: '№ 19', film_title: 'Тихая бухта', condition: 'good', status: 'busy' },
    { id: 20, film_id: 4, inventory_number: '№ 20', film_title: 'Ночной рейс', condition: 'good', status: 'free' },
    { id: 21, film_id: 5, inventory_number: '№ 21', film_title: 'Стеклянный дом', condition: 'new', status: 'free' },
    { id: 22, film_id: 2, inventory_number: '№ 22', film_title: 'Город на воде', condition: 'good', status: 'free' },
    { id: 23, film_id: 6, inventory_number: '№ 23', film_title: 'Пыль и звёзды', condition: 'good', status: 'free' },
    { id: 24, film_id: 7, inventory_number: '№ 24', film_title: 'Летний дождь', condition: 'worn', status: 'free' },
    { id: 25, film_id: 8, inventory_number: '№ 25', film_title: 'Старая мельница', condition: 'good', status: 'busy' },
    { id: 26, film_id: 9, inventory_number: '№ 26', film_title: 'Красный горизонт', condition: 'new', status: 'free' },
    { id: 27, film_id: 10, inventory_number: '№ 27', film_title: 'Молчаливый лес', condition: 'damaged', status: 'free' },
    { id: 28, film_id: 11, inventory_number: '№ 28', film_title: 'Письмо из прошлого', condition: 'good', status: 'free' },
    { id: 29, film_id: 12, inventory_number: '№ 29', film_title: 'Вокзал надежды', condition: 'worn', status: 'free' },
    { id: 30, film_id: 13, inventory_number: '№ 30', film_title: 'Остров ветров', condition: 'good', status: 'free' },
    { id: 31, film_id: 3, inventory_number: '№ 31', film_title: 'Тихая бухта', condition: 'good', status: 'free' },
    { id: 32, film_id: 4, inventory_number: '№ 32', film_title: 'Ночной рейс', condition: 'good', status: 'free' }
  ];

  const rentals = [
    { id: 1, client_id: 1, employee_id: 1, rental_date: '2026-10-25', due_date: '2026-10-28', return_date: '2026-10-27', status: 'completed' },
    { id: 2, client_id: 2, employee_id: 2, rental_date: '2026-10-26', due_date: '2026-10-29', return_date: '2026-10-29', status: 'completed' },
    { id: 3, client_id: 3, employee_id: 1, rental_date: '2026-11-01', due_date: '2026-11-04', return_date: '2026-11-03', status: 'completed' },
    { id: 4, client_id: 4, employee_id: 1, rental_date: '2026-11-02', due_date: '2026-11-05', return_date: '2026-11-05', status: 'completed' },
    { id: 5, client_id: 5, employee_id: 1, rental_date: '2026-11-03', due_date: '2026-11-06', return_date: '2026-11-08', status: 'completed' },
    { id: 6, client_id: 6, employee_id: 1, rental_date: '2026-11-10', due_date: '2026-11-13', return_date: '2026-11-12', status: 'completed' },
    { id: 7, client_id: 7, employee_id: 2, rental_date: '2026-11-04', due_date: '2026-11-07', return_date: '2026-11-06', status: 'completed' },
    { id: 8, client_id: 8, employee_id: 2, rental_date: '2026-11-05', due_date: '2026-11-08', return_date: '2026-11-09', status: 'completed' },
    { id: 9, client_id: 9, employee_id: 2, rental_date: '2026-11-06', due_date: '2026-11-09', return_date: '2026-11-09', status: 'completed' },
    { id: 10, client_id: 10, employee_id: 3, rental_date: '2026-11-07', due_date: '2026-11-10', return_date: '2026-11-10', status: 'completed' },
    { id: 11, client_id: 11, employee_id: 3, rental_date: '2026-11-08', due_date: '2026-11-11', return_date: null, status: 'active' },
    { id: 12, client_id: 12, employee_id: 4, rental_date: '2026-11-09', due_date: '2026-11-12', return_date: '2026-11-11', status: 'completed' },
    { id: 13, client_id: 13, employee_id: 5, rental_date: '2026-11-11', due_date: '2026-11-14', return_date: '2026-11-13', status: 'completed' },
    { id: 14, client_id: 14, employee_id: 6, rental_date: '2026-11-12', due_date: '2026-11-15', return_date: null, status: 'active' },
    { id: 15, client_id: 15, employee_id: 7, rental_date: '2026-11-13', due_date: '2026-11-16', return_date: '2026-11-16', status: 'completed' },
    { id: 16, client_id: 16, employee_id: 8, rental_date: '2026-11-14', due_date: '2026-11-17', return_date: '2026-11-19', status: 'completed' },
    { id: 17, client_id: 17, employee_id: 9, rental_date: '2026-11-15', due_date: '2026-11-18', return_date: '2026-11-18', status: 'completed' },
    { id: 18, client_id: 18, employee_id: 10, rental_date: '2026-11-16', due_date: '2026-11-19', return_date: null, status: 'active' },
    { id: 19, client_id: 19, employee_id: 11, rental_date: '2026-11-20', due_date: '2026-11-23', return_date: '2026-11-22', status: 'completed' },
    { id: 20, client_id: 20, employee_id: 12, rental_date: '2026-11-21', due_date: '2026-11-24', return_date: '2026-11-24', status: 'completed' },
    { id: 21, client_id: 1, employee_id: 13, rental_date: '2026-11-25', due_date: '2026-11-28', return_date: '2026-11-30', status: 'completed' },
    { id: 22, client_id: 2, employee_id: 14, rental_date: '2026-12-01', due_date: '2026-12-04', return_date: '2026-12-03', status: 'completed' },
    { id: 23, client_id: 3, employee_id: 15, rental_date: '2026-12-02', due_date: '2026-12-05', return_date: null, status: 'active' },
    { id: 24, client_id: 4, employee_id: 16, rental_date: '2026-12-03', due_date: '2026-12-06', return_date: '2026-12-05', status: 'completed' }
  ];

  const rentalItems = [
    { id: 1, rental_id: 1, copy_id: 1, issued_at: '2026-10-25 10:00+03' },
    { id: 2, rental_id: 2, copy_id: 2, issued_at: '2026-10-26 11:00+03' },
    { id: 3, rental_id: 3, copy_id: 3, issued_at: '2026-11-01 00:00+03' },
    { id: 4, rental_id: 4, copy_id: 4, issued_at: '2026-11-02 12:00+03' },
    { id: 5, rental_id: 5, copy_id: 5, issued_at: '2026-11-03 13:00+03' },
    { id: 6, rental_id: 6, copy_id: 6, issued_at: '2026-11-10 14:00+03' },
    { id: 7, rental_id: 7, copy_id: 7, issued_at: '2026-11-04 10:00+03' },
    { id: 8, rental_id: 8, copy_id: 8, issued_at: '2026-11-05 11:00+03' },
    { id: 9, rental_id: 9, copy_id: 9, issued_at: '2026-11-06 12:00+03' },
    { id: 10, rental_id: 10, copy_id: 10, issued_at: '2026-11-07 13:00+03' },
    { id: 11, rental_id: 11, copy_id: 11, issued_at: '2026-11-08 14:00+03' },
    { id: 12, rental_id: 12, copy_id: 12, issued_at: '2026-11-09 10:00+03' },
    { id: 13, rental_id: 13, copy_id: 13, issued_at: '2026-11-11 11:00+03' },
    { id: 14, rental_id: 14, copy_id: 14, issued_at: '2026-11-12 12:00+03' },
    { id: 15, rental_id: 15, copy_id: 15, issued_at: '2026-11-13 13:00+03' },
    { id: 16, rental_id: 16, copy_id: 16, issued_at: '2026-11-14 14:00+03' },
    { id: 17, rental_id: 17, copy_id: 18, issued_at: '2026-11-15 10:00+03' },
    { id: 18, rental_id: 18, copy_id: 19, issued_at: '2026-11-16 11:00+03' },
    { id: 19, rental_id: 19, copy_id: 20, issued_at: '2026-11-20 12:00+03' },
    { id: 20, rental_id: 20, copy_id: 21, issued_at: '2026-11-21 13:00+03' },
    { id: 21, rental_id: 21, copy_id: 23, issued_at: '2026-11-25 14:00+03' },
    { id: 22, rental_id: 22, copy_id: 24, issued_at: '2026-12-01 00:00+03' },
    { id: 23, rental_id: 23, copy_id: 25, issued_at: '2026-12-02 10:00+03' },
    { id: 24, rental_id: 24, copy_id: 26, issued_at: '2026-12-03 11:00+03' }
  ];

  let nextRentalId = 25;
  let nextRentalItemId = 25;
  const selectedCopyIds = new Set();

  // 2. DOM-элементы
  const copyListEl = document.getElementById('copy-list');
  const searchInputEl = document.getElementById('search-input');
  const noResultsEl = document.getElementById('no-results');
  const resetSearchBtn = document.getElementById('reset-search-btn');
  const clientSelectEl = document.getElementById('client-select');
  const selectedCopiesEl = document.getElementById('selected-copies');
  const rentalFormEl = document.getElementById('rental-form');
  const formMessageEl = document.getElementById('form-message');
  const rentalResultEl = document.getElementById('rental-result');

  // 3. Вспомогательные функции
  function getClientById(id) {
    return clients.find((c) => c.id === id);
  }

  function getCopyById(id) {
    return copies.find((c) => c.id === id);
  }

  function statusLabel(status) {
    if (status === 'free') return 'Свободен';
    if (status === 'reserved') return 'В брони';
    return 'На руках';
  }

  function statusBadgeClass(status) {
    if (status === 'free') return 'badge-free';
    if (status === 'reserved') return 'badge-reserved';
    return 'badge-busy';
  }

  function fillClientSelect() {
    clients.forEach((client) => {
      const option = document.createElement('option');
      option.value = String(client.id);
      option.textContent = client.full_name;
      clientSelectEl.appendChild(option);
    });
  }

  function updateSelectedSummary() {
    const nums = Array.from(selectedCopyIds)
      .sort((a, b) => a - b)
      .map((id) => {
        const copy = getCopyById(id);
        return copy ? copy.inventory_number : `№ ${id}`;
      });

    selectedCopiesEl.textContent = nums.length ? nums.join(', ') : 'ничего не выбрано';
  }

  function showMessage(text, type) {
    formMessageEl.hidden = false;
    formMessageEl.className = `form-message ${type}`;
    formMessageEl.textContent = text;
  }

  function clearMessage() {
    formMessageEl.hidden = true;
    formMessageEl.textContent = '';
    formMessageEl.className = 'form-message';
  }

  const FILM_ICON_SVG = `
    <svg class="icon copy-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
      <rect width="18" height="18" x="3" y="3" rx="2" />
      <path d="M7 3v18" /><path d="M3 7.5h4" /><path d="M3 12h18" />
      <path d="M3 16.5h4" /><path d="M17 3v18" /><path d="M17 7.5h4" /><path d="M17 16.5h4" />
    </svg>
  `;

  // 4. Рендер списка экземпляров + поиск
  function renderCopies() {
    const query = searchInputEl.value.trim().toLowerCase();

    const filtered = copies.filter((copy) => {
      if (!query) return true;
      return (
        copy.film_title.toLowerCase().includes(query) ||
        copy.inventory_number.toLowerCase().includes(query) ||
        String(copy.id) === query.replace('№', '').trim()
      );
    });

    copyListEl.innerHTML = '';

    if (filtered.length === 0) {
      noResultsEl.hidden = false;
      return;
    }

    noResultsEl.hidden = true;

    filtered.forEach((copy) => {
      const li = document.createElement('li');
      li.className = `copy-row${selectedCopyIds.has(copy.id) ? ' selected' : ''}`;
      li.dataset.copyId = String(copy.id);
      li.dataset.filmTitle = copy.film_title;
      li.dataset.status = copy.status;

      li.innerHTML = `
        <input type="checkbox" ${selectedCopyIds.has(copy.id) ? 'checked' : ''} aria-label="Выбрать диск ${copy.inventory_number}" />
        ${FILM_ICON_SVG}
        <span class="copy-num">${copy.inventory_number}</span>
        <span class="copy-title">${copy.film_title}</span>
        <span class="badge ${statusBadgeClass(copy.status)}">${statusLabel(copy.status)}</span>
      `;

      const checkbox = li.querySelector('input[type="checkbox"]');
      checkbox.addEventListener('change', () => {
        if (checkbox.checked) {
          selectedCopyIds.add(copy.id);
        } else {
          selectedCopyIds.delete(copy.id);
        }
        li.classList.toggle('selected', checkbox.checked);
        updateSelectedSummary();
      });

      copyListEl.appendChild(li);
    });
  }

  searchInputEl.addEventListener('input', renderCopies);

  resetSearchBtn.addEventListener('click', () => {
    searchInputEl.value = '';
    renderCopies();
    searchInputEl.focus();
  });

  // 5. Обработка формы брони (операция из ДЗ 5)
  rentalFormEl.addEventListener('submit', (event) => {
    event.preventDefault();
    clearMessage();
    rentalResultEl.hidden = true;
    rentalResultEl.innerHTML = '';

    const clientIdRaw = clientSelectEl.value;
    const clientId = Number(clientIdRaw);

    if (!clientIdRaw || !getClientById(clientId)) {
      showMessage('Выберите клиента перед оформлением брони.', 'error');
      return;
    }

    if (selectedCopyIds.size === 0) {
      showMessage('Выберите хотя бы один диск для брони.', 'error');
      return;
    }

    const chosenIds = Array.from(selectedCopyIds);
    if (new Set(chosenIds).size !== chosenIds.length) {
      showMessage('Один и тот же диск не может встречаться в брони дважды.', 'error');
      return;
    }

    const chosenCopies = [];
    for (const copyId of chosenIds) {
      const copy = getCopyById(copyId);
      if (!copy) {
        showMessage(`Экземпляр № ${copyId} не найден в каталоге.`, 'error');
        return;
      }
      if (copy.status === 'reserved') {
        showMessage(`Диск ${copy.inventory_number} уже забронирован. Уберите его из списка или выберите другой.`, 'error');
        return;
      }
      if (copy.status === 'busy') {
        showMessage(`Диск ${copy.inventory_number} уже на руках. Уберите его из списка или выберите другой.`, 'error');
        return;
      }
      chosenCopies.push(copy);
    }

    // Успех: создаём связанные записи (бронь + позиции)
    const newRentalId = nextRentalId++;
    rentals.push({
      id: newRentalId,
      client_id: clientId,
      employee_id: 1,
      rental_date: '2026-12-06',
      due_date: '2026-12-09',
      return_date: null,
      status: 'active'
    });

    chosenCopies.forEach((copy) => {
      rentalItems.push({
        id: nextRentalItemId++,
        rental_id: newRentalId,
        copy_id: copy.id,
        issued_at: '2026-12-06T10:00:00+03:00'
      });
      copy.status = 'reserved';
    });

    selectedCopyIds.clear();
    updateSelectedSummary();
    renderCopies();

    const client = getClientById(clientId);
    const disksHtml = chosenCopies
      .map(
        (copy) => `
          <div class="result-disk">
            <span class="result-disk-num">${copy.inventory_number}</span>
            <span class="result-disk-title">${copy.film_title}</span>
            <span class="badge badge-reserved">В брони</span>
          </div>
        `
      )
      .join('');

    rentalResultEl.innerHTML = `
      <div class="result-header">
        <span class="result-title">Бронь № ${newRentalId} оформлена</span>
        <span class="result-client">${client.full_name}</span>
      </div>
      <div class="result-disks">${disksHtml}</div>
    `;
    rentalResultEl.hidden = false;

    showMessage(`Бронь № ${newRentalId} успешно оформлена.`, 'success');
  });

  // 6. Переключение темы
  function initTheme() {
    const root = document.documentElement;
    const btn = document.getElementById('theme-toggle');
    const label = btn.querySelector('.theme-label');

    let saved = 'light';
    try {
      saved = localStorage.getItem('kadr-theme') || 'light';
    } catch (e) {
      saved = 'light';
    }

    root.setAttribute('data-theme', saved);

    function updateThemeButton() {
      const isDark = root.getAttribute('data-theme') === 'dark';
      label.textContent = isDark ? 'Светлая' : 'Тёмная';
      btn.title = isDark ? 'Включить светлую тему' : 'Включить тёмную тему';
      btn.setAttribute('aria-pressed', String(isDark));
    }

    updateThemeButton();

    btn.addEventListener('click', () => {
      const next = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
      root.setAttribute('data-theme', next);
      try {
        localStorage.setItem('kadr-theme', next);
      } catch (e) {
        /* localStorage может быть недоступен для file://, игнорируем */
      }
      updateThemeButton();
    });
  }

  // 7. Инициализация
  fillClientSelect();
  updateSelectedSummary();
  renderCopies();
  initTheme();
  
  window.clients = clients;
  window.copies = copies;
  window.rentals = rentals;
  window.rentalItems = rentalItems;
})();