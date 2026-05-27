(function () {
    'use strict';

    var formDef          = null;
    var statusDef        = null;
    var validationErrors = {};

    // -------------------------------------------------------------------------
    // Bootstrap
    // -------------------------------------------------------------------------

    document.addEventListener('DOMContentLoaded', function () {
        loadForm();
        initMenu();
    });

    // -------------------------------------------------------------------------
    // Menu
    // -------------------------------------------------------------------------

    function initMenu() {
        var btn      = document.getElementById('menu-btn');
        var dropdown = document.getElementById('menu-dropdown');
        if (!btn || !dropdown) return;

        btn.addEventListener('click', function (e) {
            e.stopPropagation();
            var open = dropdown.classList.toggle('open');
            btn.classList.toggle('open', open);
        });

        document.addEventListener('click', function () {
            dropdown.classList.remove('open');
            btn.classList.remove('open');
        });

        document.getElementById('menu-scripts').addEventListener('click', function () {
            // TODO: implement Scripts panel
        });

        document.getElementById('menu-help').addEventListener('click', function () {
            // TODO: implement Help panel
        });
    }

    function loadForm() {
        fetch('/api/form')
            .then(function (r) { return r.json(); })
            .then(function (data) {
                formDef   = data.form;
                statusDef = data.status;
                renderAll();
            })
            .catch(function (err) {
                console.error('Failed to load form:', err);
            });
    }

    // -------------------------------------------------------------------------
    // Render
    // -------------------------------------------------------------------------

    function renderAll() {
        renderTitlebar();
        renderSidebar();
        renderHeader();
        renderFields();
    }

    function renderTitlebar() {
        document.title = '​';
    }

    function renderHeader() {
        var title = document.getElementById('main-title');
        var desc  = document.getElementById('main-desc');
        if (title) title.textContent = formDef.title;
        if (desc)  desc.textContent  = formDef.description;
    }

    function renderSidebar() {
        renderSequence();
        renderStatus();
    }

    function renderSequence() {
        var list = document.getElementById('seq-list');
        if (!list) return;
        list.innerHTML = '';
        formDef.sequence.forEach(function (step, i) {
            var el = document.createElement('div');
            el.className = 'seq-item' + (i === formDef.currentStep ? ' active' : '');
            el.textContent = pad(i + 1) + '  ' + step;
            list.appendChild(el);
        });
    }

    function renderStatus() {
        var container = document.getElementById('sidebar-status');
        if (!container) return;
        container.innerHTML = '';
        statusDef.forEach(function (item) {
            var el = document.createElement('div');
            el.className = 'status-item';
            el.innerHTML =
                '<div class="status-dot ' + item.state + '"></div>' +
                '<div class="status-label">' + esc(item.label) + '</div>';
            container.appendChild(el);
        });
    }

    function renderFields() {
        var group = document.getElementById('field-group');
        if (!group) return;
        group.innerHTML = '';

        formDef.layout.forEach(function (row) {
            var rowEl = document.createElement('div');
            rowEl.className = 'field-row cols-' + row.length;

            row.forEach(function (fieldName) {
                var def = formDef.fields[fieldName];
                if (!def) return;
                rowEl.appendChild(buildFieldEl(fieldName, def));
            });

            group.appendChild(rowEl);
        });
    }

    function buildFieldEl(name, def) {
        var wrapper = document.createElement('div');
        wrapper.className = 'field';

        var label = document.createElement('div');
        label.className = 'field-label';
        label.textContent = def.label.toUpperCase();
        wrapper.appendChild(label);

        var input = buildInputEl(name, def);
        wrapper.appendChild(input);

        if (def.validation) {
            var errorEl = document.createElement('div');
            errorEl.className = 'field-error';
            errorEl.id        = name + '-error';
            errorEl.style.display = 'none';
            wrapper.appendChild(errorEl);
        }

        if (def.hint) {
            var hint = document.createElement('div');
            hint.className = 'field-hint';
            hint.textContent = def.hint;
            wrapper.appendChild(hint);
        }

        return wrapper;
    }

    function buildInputEl(name, def) {
        var el;

        switch (def.type) {
            case 'select':
                el = document.createElement('select');
                el.className = 'field-select';
                el.id   = name;
                el.name = name;
                if (def.enabled === false) el.disabled = true;

                if (def.placeholder) {
                    var placeholder = document.createElement('option');
                    placeholder.value    = '';
                    placeholder.disabled = true;
                    placeholder.selected = true;
                    placeholder.textContent = def.placeholder;
                    el.appendChild(placeholder);
                }

                (def.options || []).forEach(function (opt) {
                    var option = document.createElement('option');
                    option.value       = opt;
                    option.textContent = opt;
                    el.appendChild(option);
                });

                if (def.events && def.events.change) {
                    el.addEventListener('change', function () {
                        handleFieldEvent(def.events.change, name, el.value);
                    });
                }

                if (def.validation) {
                    el.addEventListener('change', function () {
                        var errors = validateFieldSync(name, def, el.value);
                        setFieldError(name, errors);
                    });
                }
                break;

            case 'checkbox':
                var wrapper = document.createElement('label');
                wrapper.className = 'field-checkbox' + (def.enabled === false ? ' disabled' : '');

                el = document.createElement('input');
                el.type    = 'checkbox';
                el.id      = name;
                el.name    = name;
                el.checked = def.default === true;
                if (def.enabled === false) el.disabled = true;

                wrapper.appendChild(el);
                wrapper.appendChild(document.createTextNode(' ' + (def.label || '')));
                return wrapper;

            default: // text
                el = document.createElement('input');
                el.type      = 'text';
                el.className = 'field-input';
                el.id        = name;
                el.name      = name;
                if (def.placeholder)                              el.placeholder = def.placeholder;
                if (def.validation && def.validation.maxlength)  el.maxLength   = def.validation.maxlength;
                if (def.enabled === false)                        el.disabled    = true;

                if (def.validation) {
                    el.addEventListener('blur', function () {
                        runFieldValidation(name, def, el.value);
                    });
                }
                break;
        }

        return el;
    }

    // -------------------------------------------------------------------------
    // Field events
    // -------------------------------------------------------------------------

    function handleFieldEvent(eventName, fieldName, value) {
        fetch('/api/event', {
            method:  'POST',
            headers: { 'Content-Type': 'application/json' },
            body:    JSON.stringify({ event: eventName, field: fieldName, value: value })
        })
        .then(function (r) { return r.json(); })
        .then(function (updates) { applyFieldUpdates(updates); })
        .catch(function (err) { console.error('Event error:', err); });
    }

    function applyFieldUpdates(updates) {
        Object.keys(updates).forEach(function (fieldName) {
            var update  = updates[fieldName];
            var el      = document.getElementById(fieldName);
            if (!el) return;

            if (update.hasOwnProperty('enabled')) {
                el.disabled = !update.enabled;
                var label = el.closest('.field-checkbox');
                if (label) {
                    if (update.enabled) label.classList.remove('disabled');
                    else                label.classList.add('disabled');
                }
            }

            if (update.options !== undefined && el.tagName === 'SELECT') {
                var current = el.value;
                // keep placeholder option if present
                while (el.options.length > 0 && !el.options[0].disabled) {
                    el.remove(0);
                }
                // if first option is not placeholder, clear completely
                if (el.options.length === 0 || !el.options[0].disabled) {
                    el.innerHTML = '';
                }
                update.options.forEach(function (opt) {
                    var option = document.createElement('option');
                    option.value       = opt;
                    option.textContent = opt;
                    if (opt === current) option.selected = true;
                    el.appendChild(option);
                });
            }

            if (update.value !== undefined) {
                if (el.type === 'checkbox') el.checked = update.value === true || update.value === 'true';
                else                        el.value   = update.value;
            }
        });
    }

    // -------------------------------------------------------------------------
    // Validation
    // -------------------------------------------------------------------------

    function validateFieldSync(name, def, value) {
        var errors = [];
        if (!def.validation) return errors;
        var v = def.validation;

        if (v.required && (!value || value.trim() === '')) {
            errors.push('This field is required.');
        }
        if (v.maxlength && value.length > v.maxlength) {
            errors.push('Maximum ' + v.maxlength + ' characters.');
        }
        if (v.pattern && value !== '') {
            if (!new RegExp(v.pattern).test(value)) {
                errors.push('Value does not match expected format.');
            }
        }

        return errors;
    }

    function validateFieldFunctions(name, value, callback) {
        fetch('/api/validate', {
            method:  'POST',
            headers: { 'Content-Type': 'application/json' },
            body:    JSON.stringify({ field: name, value: value })
        })
        .then(function (r) { return r.json(); })
        .then(function (result) { callback(result.valid, result.message); })
        .catch(function () { callback(true); });
    }

    function runFieldValidation(name, def, value) {
        var syncErrors = validateFieldSync(name, def, value);
        if (syncErrors.length > 0) {
            setFieldError(name, syncErrors);
            return;
        }

        if (def.validation && def.validation.functions && def.validation.functions.length > 0) {
            validateFieldFunctions(name, value, function (valid, message) {
                setFieldError(name, valid ? [] : [message || 'Validation check failed.']);
            });
        } else {
            setFieldError(name, []);
        }
    }

    function setFieldError(name, errors) {
        var errorEl = document.getElementById(name + '-error');
        var inputEl = document.getElementById(name);

        if (errors.length > 0) {
            validationErrors[name] = errors;
            if (errorEl) { errorEl.textContent = errors[0]; errorEl.style.display = ''; }
            if (inputEl) inputEl.classList.add('invalid');
        } else {
            delete validationErrors[name];
            if (errorEl) { errorEl.textContent = ''; errorEl.style.display = 'none'; }
            if (inputEl) inputEl.classList.remove('invalid');
        }
    }

    // -------------------------------------------------------------------------
    // Submit / Cancel
    // -------------------------------------------------------------------------

    function collectValues() {
        var data = {};
        var inputs = document.querySelectorAll('input[name], select[name]');
        for (var i = 0; i < inputs.length; i++) {
            var el = inputs[i];
            data[el.name] = el.type === 'checkbox' ? (el.checked ? 'true' : 'false') : el.value;
        }
        return data;
    }

    window.submitForm = function () {
        var values = collectValues();

        // Run sync validators for all fields up front
        Object.keys(formDef.fields).forEach(function (name) {
            var def = formDef.fields[name];
            if (!def.validation) return;
            var errors = validateFieldSync(name, def, values[name] || '');
            setFieldError(name, errors);
        });

        if (Object.keys(validationErrors).length > 0) return;

        // Collect fields that need server-side function validation
        var fieldsToValidate = Object.keys(formDef.fields).filter(function (name) {
            var def = formDef.fields[name];
            return def.validation && def.validation.functions && def.validation.functions.length > 0;
        });

        if (fieldsToValidate.length === 0) {
            doSubmit();
            return;
        }

        var btn = document.getElementById('btn-submit');
        if (btn) { btn.disabled = true; btn.textContent = 'VALIDATING...'; }

        var remaining = fieldsToValidate.length;

        fieldsToValidate.forEach(function (name) {
            validateFieldFunctions(name, values[name] || '', function (valid, message) {
                setFieldError(name, valid ? [] : [message || 'Validation check failed.']);
                remaining--;
                if (remaining === 0) {
                    if (Object.keys(validationErrors).length === 0) {
                        doSubmit();
                    } else {
                        if (btn) { btn.disabled = false; btn.textContent = 'BEGIN SEQUENCE'; }
                    }
                }
            });
        });
    };

    function doSubmit() {
        var btn = document.getElementById('btn-submit');
        if (btn) { btn.disabled = true; btn.textContent = 'SUBMITTING...'; }

        fetch('/api/submit', {
            method:  'POST',
            headers: { 'Content-Type': 'application/json' },
            body:    JSON.stringify(collectValues())
        })
        .then(function () { window.close(); })
        .catch(function (err) {
            console.error('Submit error:', err);
            if (btn) { btn.disabled = false; btn.textContent = 'BEGIN SEQUENCE'; }
        });
    }

    window.cancelForm = function () {
        fetch('/api/cancel', {
            method:  'POST',
            headers: { 'Content-Type': 'application/json' },
            body:    '{}'
        })
        .then(function () { window.close(); });
    };


    // -------------------------------------------------------------------------
    // Utilities
    // -------------------------------------------------------------------------

    function pad(n) {
        return n < 10 ? '0' + n : '' + n;
    }

    function esc(str) {
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

}());
