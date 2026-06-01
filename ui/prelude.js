(function () {
    'use strict';

    var formDef          = null;
    var statusDef        = null;
    var layoutDef        = 'full';
    var validationErrors = {};  // fieldId -> [error strings]
    var currentStepIndex = 0;
    var stepValidity     = {};  // stepId -> true|false (undefined = not yet validated)
    var storedValues     = {};  // fieldId -> value, persists across step renders
    var menuData         = null; // cached /api/menu response

    // -------------------------------------------------------------------------
    // Bootstrap
    // -------------------------------------------------------------------------

    document.addEventListener('DOMContentLoaded', function () {
        loadForm();
        loadMenu();
        initMenu();
        initPanel();
    });

    // -------------------------------------------------------------------------
    // Menu
    // -------------------------------------------------------------------------

    function loadMenu() {
        fetch('/api/menu')
            .then(function (r) { return r.json(); })
            .then(function (data) {
                menuData = data;
                buildMenuDropdown(data);
                updateFooterMeta(data);
            })
            .catch(function (err) { console.error('Menu load error:', err); });
    }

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
    }

    function buildMenuDropdown(data) {
        var dropdown = document.getElementById('menu-dropdown');
        if (!dropdown) return;
        dropdown.innerHTML = '';

        var about = document.createElement('div');
        about.className   = 'menu-item';
        about.textContent = 'ABOUT';
        about.addEventListener('click', function () {
            closeMenu();
            openAboutPanel(data.about);
        });
        dropdown.appendChild(about);

        if (data.entries && data.entries.length > 0) {
            data.entries.forEach(function (entry, i) {
                var item = document.createElement('div');
                item.className   = 'menu-item';
                item.textContent = entry.label.toUpperCase();
                (function (idx) {
                    item.addEventListener('click', function () {
                        closeMenu();
                        openActionPanel(idx);
                    });
                }(i));
                dropdown.appendChild(item);
            });
        }
    }

    function updateFooterMeta(data) {
        var meta = document.getElementById('footer-meta');
        if (!meta || !data.about || !data.about.workflow) return;
        var wf = data.about.workflow;
        meta.textContent = (wf.name || 'prelude') + '  v' + (wf.version || '0.0.0');
    }

    function closeMenu() {
        var dropdown = document.getElementById('menu-dropdown');
        var btn      = document.getElementById('menu-btn');
        if (dropdown) dropdown.classList.remove('open');
        if (btn)      btn.classList.remove('open');
    }

    // -------------------------------------------------------------------------
    // Panel
    // -------------------------------------------------------------------------

    function initPanel() {
        var overlay = document.getElementById('panel-overlay');
        var close   = document.getElementById('panel-close');
        if (overlay) {
            overlay.addEventListener('click', function (e) {
                if (e.target === overlay) closePanel();
            });
        }
        if (close) {
            close.addEventListener('click', closePanel);
        }
    }

    function openPanel(title, bodyHtml) {
        var overlay    = document.getElementById('panel-overlay');
        var panelTitle = document.getElementById('panel-title');
        var panelBody  = document.getElementById('panel-body');
        if (!overlay) return;
        if (panelTitle) panelTitle.textContent = title.toUpperCase();
        if (panelBody)  panelBody.innerHTML    = bodyHtml;
        overlay.classList.add('open');
    }

    function closePanel() {
        var overlay = document.getElementById('panel-overlay');
        if (overlay) overlay.classList.remove('open');
    }

    function openAboutPanel(about) {
        var wf  = (about && about.workflow) || {};
        var rt  = (about && about.runtime)  || {};
        var fw  = (about && about.framework_version) || '0.0.0';
        var chromeMatch = navigator.userAgent.match(/Chrome\/([\d.]+)/);
        var chromeVer   = chromeMatch ? chromeMatch[1] : 'unknown';

        var html =
            '<div class="about-mark">' +
                '<div class="brand-top">' +
                    '<div class="brand-accent"></div>' +
                    '<div class="brand-rule"></div>' +
                '</div>' +
                '<div class="brand-name">PRELUDE</div>' +
            '</div>' +
            '<div class="about-fw-row">' +
                '<div class="about-fw-version">FRAMEWORK  v' + esc(fw) + '</div>' +
                '<span class="about-version-pill pill-dim" id="about-version-pill">CHECKING...</span>' +
            '</div>' +
            '<div class="about-rule"></div>' +
            '<div class="about-section-label">WORKFLOW</div>' +
            '<div class="about-row"><div class="about-key">NAME</div><div class="about-val">'      + esc(wf.name      || '') + '</div></div>' +
            '<div class="about-row"><div class="about-key">VERSION</div><div class="about-val">v'  + esc(wf.version   || '') + '</div></div>' +
            '<div class="about-row"><div class="about-key">PUBLISHER</div><div class="about-val">' + esc(wf.publisher || '') + '</div></div>' +
            '<div class="about-rule"></div>' +
            '<div class="about-section-label">RUNTIME</div>' +
            '<div class="about-row"><div class="about-key">PATH</div><div class="about-val">'       + esc(rt.workflow_path      || '') + '</div></div>' +
            '<div class="about-row"><div class="about-key">POWERSHELL</div><div class="about-val">v' + esc(rt.powershell_version || '') + '</div></div>' +
            '<div class="about-row"><div class="about-key">CHROME</div><div class="about-val">v'    + esc(chromeVer)               + '</div></div>' +
            '<div class="about-rule"></div>' +
            '<div class="about-links">' +
                '<a class="about-link" href="https://github.com/dustinestes/Prelude" target="_blank">GITHUB</a>' +
                '<a class="about-link" href="https://github.com/dustinestes/Prelude/tree/main/docs" target="_blank">DOCS</a>' +
                '<a class="about-link" href="https://github.com/dustinestes/Prelude/blob/main/LICENSE" target="_blank">LICENSE</a>' +
            '</div>';

        openPanel('ABOUT', html);
        checkLatestVersion(fw);
    }

    function checkLatestVersion(currentVersion) {
        var current = (currentVersion || '').replace(/^v/, '');
        var pill    = document.getElementById('about-version-pill');
        if (!pill) return;

        fetch('https://api.github.com/repos/dustinestes/Prelude/releases/latest')
            .then(function (r) {
                if (!r.ok) { throw new Error('request failed'); }
                return r.json();
            })
            .then(function (data) {
                var latest = (data.tag_name || '').replace(/^v/, '');
                if (!latest) {
                    pill.textContent = 'UNKNOWN';
                    pill.className   = 'about-version-pill pill-dim';
                } else if (latest === current) {
                    pill.textContent = 'UP TO DATE';
                    pill.className   = 'about-version-pill pill-ok';
                } else {
                    pill.textContent = 'v' + latest + ' AVAILABLE';
                    pill.className   = 'about-version-pill pill-warn';
                }
            })
            .catch(function () {
                pill.textContent = 'UNKNOWN';
                pill.className   = 'about-version-pill pill-dim';
            });
    }

    function openActionPanel(index) {
        if (!menuData || !menuData.entries || index >= menuData.entries.length) return;
        var entry = menuData.entries[index];
        var title = (entry.title || entry.label).toUpperCase();

        openPanel(title, '<div class="panel-loading">LOADING...</div>');

        fetch('/api/menu/action', {
            method:  'POST',
            headers: { 'Content-Type': 'application/json' },
            body:    JSON.stringify({ index: index })
        })
        .then(function (r) { return r.json(); })
        .then(function (result) {
            var panelBody = document.getElementById('panel-body');
            if (panelBody) {
                panelBody.innerHTML = '<pre class="panel-content">' + esc(result.content || '') + '</pre>';
            }
        })
        .catch(function () {
            var panelBody = document.getElementById('panel-body');
            if (panelBody) {
                panelBody.innerHTML = '<pre class="panel-content">Error loading content.</pre>';
            }
        });
    }

    function loadForm() {
        fetch('/api/form')
            .then(function (r) { return r.json(); })
            .then(function (data) {
                formDef   = data.form;
                statusDef = data.status;
                layoutDef = data.layout || 'full';
                applyLayout(layoutDef);
                renderAll();
                var overlay = document.getElementById('loading-overlay');
                if (overlay) overlay.classList.add('hidden');
            })
            .catch(function (err) {
                console.error('Failed to load form:', err);
            });
    }

    function applyLayout(layout) {
        var app = document.querySelector('.app');
        if (app) app.className = 'app layout-' + layout;
    }

    // -------------------------------------------------------------------------
    // Render
    // -------------------------------------------------------------------------

    function renderAll() {
        renderTitlebar();
        renderHeader();
        renderStatus();
        renderSteps();
        renderStepIndicator();
        renderCurrentStep();
        updateFooterButtons();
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

    function renderSteps() {
        var list = document.getElementById('seq-list');
        if (!list) return;
        list.innerHTML = '';

        var displayIndex = 0;
        formDef.steps.forEach(function (step, i) {
            if (!step.visible) return;
            displayIndex++;

            var el      = document.createElement('div');
            var classes = ['seq-item'];

            if (i === currentStepIndex)                  classes.push('active');
            else if (!step.enabled)                      classes.push('disabled');
            else                                         classes.push('clickable');
            if (stepValidity[step.id] === false)         classes.push('invalid');

            el.className  = classes.join(' ');
            el.textContent = pad(displayIndex) + '  ' + step.title;

            if (step.enabled && i !== currentStepIndex) {
                (function (idx) {
                    el.addEventListener('click', function () { goToStep(idx); });
                }(i));
            }

            list.appendChild(el);
        });
    }

    function renderStatus() {
        var containerId = layoutDef === 'minimal' ? 'app-footer-status' : 'sidebar-status';
        var container   = document.getElementById(containerId);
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

    function renderStepIndicator() {
        var el = document.getElementById('app-footer-step');
        if (!el || layoutDef !== 'minimal' || !formDef) { if (el) el.textContent = ''; return; }

        var visibleSteps = formDef.steps.filter(function (s) { return s.visible !== false; });
        var visibleCurrent = 0;
        for (var i = 0; i <= currentStepIndex; i++) {
            if (formDef.steps[i] && formDef.steps[i].visible !== false) { visibleCurrent++; }
        }
        el.textContent = visibleCurrent + ' / ' + visibleSteps.length;
    }

    function renderCurrentStep() {
        var group = document.getElementById('field-group');
        if (!group) return;
        group.innerHTML = '';

        var step = formDef.steps[currentStepIndex];
        if (!step) return;

        var widthMap = { 'full': 'field-full', '3/4': 'field-3-4', '1/2': 'field-1-2', '1/4': 'field-1-4' };

        // Normalize to array — PowerShell 5.1 can serialize single-element arrays as bare objects
        var fields = Array.isArray(step.fields) ? step.fields : (step.fields ? [step.fields] : []);
        fields.forEach(function (def) {
            var widthClass = widthMap[def.width] || 'field-full';
            group.appendChild(buildFieldEl(def.id, def, widthClass));
        });
    }

    function updateFooterButtons() {
        var btnBack   = document.getElementById('btn-back');
        var btnNext   = document.getElementById('btn-next');
        var btnSubmit = document.getElementById('btn-submit');
        var btnCancel = document.querySelector('.btn-cancel');

        if (layoutDef === 'message') {
            var submitLabel = (formDef && formDef.buttons && formDef.buttons.submit) ? formDef.buttons.submit : 'OK';
            var cancelLabel = (formDef && formDef.buttons && formDef.buttons.cancel) ? formDef.buttons.cancel : 'CANCEL';
            if (btnBack)   btnBack.style.display   = 'none';
            if (btnNext)   btnNext.style.display   = 'none';
            if (btnSubmit) { btnSubmit.style.display = ''; btnSubmit.textContent = submitLabel; }
            if (btnCancel) btnCancel.textContent = cancelLabel;
            return;
        }

        var isFirst = currentStepIndex === 0;
        var isLast  = currentStepIndex === formDef.steps.length - 1;

        if (btnBack)   btnBack.style.display   = isFirst ? 'none' : '';
        if (btnNext)   btnNext.style.display   = isLast  ? 'none' : '';
        if (btnSubmit) btnSubmit.style.display = isLast  ? ''     : 'none';
    }

    // -------------------------------------------------------------------------
    // Step navigation
    // -------------------------------------------------------------------------

    window.nextStep = function () {
        var step = formDef.steps[currentStepIndex];
        if (!step) return;

        var hasErrors = validateStepSync(step);
        if (hasErrors) {
            stepValidity[step.id] = false;
            renderSteps();
            return;
        }

        stepValidity[step.id] = true;
        storeCurrentValues();

        // Find next enabled step
        var next = currentStepIndex + 1;
        while (next < formDef.steps.length && !formDef.steps[next].enabled) {
            next++;
        }

        if (next < formDef.steps.length) {
            currentStepIndex = next;
            validationErrors = {};
            renderSteps();
            renderStepIndicator();
            renderCurrentStep();
            updateFooterButtons();
        }
    };

    window.prevStep = function () {
        storeCurrentValues();

        var prev = currentStepIndex - 1;
        while (prev >= 0 && !formDef.steps[prev].enabled) {
            prev--;
        }

        if (prev >= 0) {
            currentStepIndex = prev;
            validationErrors = {};
            renderSteps();
            renderStepIndicator();
            renderCurrentStep();
            updateFooterButtons();
        }
    };

    function goToStep(index) {
        if (index < 0 || index >= formDef.steps.length) return;
        if (!formDef.steps[index].enabled) return;

        storeCurrentValues();
        currentStepIndex = index;
        validationErrors = {};
        renderSteps();
        renderStepIndicator();
        renderCurrentStep();
        updateFooterButtons();
    }

    // -------------------------------------------------------------------------
    // Field rendering
    // -------------------------------------------------------------------------

    function buildFieldEl(name, def, widthClass) {
        var wrapper = document.createElement('div');
        wrapper.className = 'field ' + (widthClass || 'field-full');

        if (def.type !== 'checkbox') {
            var label = document.createElement('div');
            label.className = 'field-label';
            label.textContent = (def.label || '').toUpperCase();
            wrapper.appendChild(label);
        }

        var input = buildInputEl(name, def);
        wrapper.appendChild(input);

        if (def.validation) {
            var errorEl = document.createElement('div');
            errorEl.className     = 'field-error';
            errorEl.id            = name + '-error';
            errorEl.style.display = 'none';
            wrapper.appendChild(errorEl);
        }

        if (def.hint) {
            var hint = document.createElement('div');
            hint.className   = 'field-hint';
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
                el.id        = name;
                el.name      = name;
                if (def.enabled === false) el.disabled = true;

                if (def.placeholder) {
                    var placeholder = document.createElement('option');
                    placeholder.value       = '';
                    placeholder.disabled    = true;
                    placeholder.selected    = true;
                    placeholder.textContent = def.placeholder;
                    el.appendChild(placeholder);
                }

                var opts = Array.isArray(def.options) ? def.options : [];
                opts.forEach(function (opt) {
                    var option = document.createElement('option');
                    option.value       = opt;
                    option.textContent = opt;
                    el.appendChild(option);
                });

                if (storedValues[name] !== undefined) el.value = storedValues[name];

                if (def.events && def.events.change) {
                    el.addEventListener('change', function () {
                        handleFieldEvent(def.events.change, name, el.value);
                    });
                }

                if (def.validation) {
                    el.addEventListener('change', function () {
                        setFieldError(name, validateFieldSync(def, el.value));
                    });
                }
                break;

            case 'multiselect':
                el = document.createElement('select');
                el.className = 'field-select field-multiselect';
                el.id        = name;
                el.name      = name;
                el.multiple  = true;
                if (def.enabled === false) el.disabled = true;

                var msOpts = Array.isArray(def.options) ? def.options : [];
                msOpts.forEach(function (opt) {
                    var option = document.createElement('option');
                    option.value       = opt;
                    option.textContent = opt;
                    el.appendChild(option);
                });

                if (storedValues[name] !== undefined) {
                    var msStored = storedValues[name].split(',').filter(Boolean);
                    for (var msIdx = 0; msIdx < el.options.length; msIdx++) {
                        el.options[msIdx].selected = msStored.indexOf(el.options[msIdx].value) !== -1;
                    }
                }

                if (def.events && def.events.change) {
                    el.addEventListener('change', function () {
                        handleFieldEvent(def.events.change, name, getMultiselectValue(el));
                    });
                }

                if (def.validation) {
                    el.addEventListener('change', function () {
                        setFieldError(name, validateFieldSync(def, getMultiselectValue(el)));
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
                el.checked = storedValues[name] !== undefined ? storedValues[name] === 'true' : def.default === true;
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
                if (def.placeholder)                             el.placeholder = def.placeholder;
                if (def.validation && def.validation.maxlength) el.maxLength   = def.validation.maxlength;
                if (def.enabled === false)                       el.disabled    = true;
                if (storedValues[name] !== undefined)            el.value       = storedValues[name];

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

    function findFieldDef(fieldName) {
        for (var i = 0; i < formDef.steps.length; i++) {
            var fields = Array.isArray(formDef.steps[i].fields) ? formDef.steps[i].fields : (formDef.steps[i].fields ? [formDef.steps[i].fields] : []);
            for (var j = 0; j < fields.length; j++) {
                if (fields[j].id === fieldName) return fields[j];
            }
        }
        return null;
    }

    function applyFieldUpdates(updates) {
        Object.keys(updates).forEach(function (fieldName) {
            var update = updates[fieldName];

            // Always update formDef so off-step fields reflect the correct state when their step renders
            var def = findFieldDef(fieldName);
            if (def) {
                if (update.options !== undefined) def.options = Array.isArray(update.options) ? update.options : (update.options ? [update.options] : []);
                if (update.hasOwnProperty('enabled')) def.enabled = update.enabled;
                if (update.value   !== undefined) def.value   = update.value;
            }

            // Apply to DOM only if the element is currently rendered
            var el = document.getElementById(fieldName);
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
                // Preserve the disabled placeholder, replace everything else
                var placeholder = (el.options.length > 0 && el.options[0].disabled) ? el.options[0].cloneNode(true) : null;
                el.innerHTML = '';
                if (placeholder) el.appendChild(placeholder);
                var opts = Array.isArray(update.options) ? update.options : (update.options ? [update.options] : []);
                opts.forEach(function (opt) {
                    var option = document.createElement('option');
                    option.value       = opt;
                    option.textContent = opt;
                    el.appendChild(option);
                });
                el.value = '';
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

    function validateStepSync(step) {
        var hasErrors = false;
        var fields = Array.isArray(step.fields) ? step.fields : (step.fields ? [step.fields] : []);
        fields.forEach(function (def) {
            if (!def.validation) return;
            var el    = document.getElementById(def.id);
            var value = el ? (el.type === 'checkbox' ? (el.checked ? 'true' : 'false') : (el.multiple ? getMultiselectValue(el) : el.value)) : '';
            var errors = validateFieldSync(def, value);
            setFieldError(def.id, errors);
            if (errors.length > 0) hasErrors = true;
        });
        return hasErrors;
    }

    function validateFieldSync(def, value) {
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
        var syncErrors = validateFieldSync(def, value);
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

    function storeCurrentValues() {
        var inputs = document.querySelectorAll('input[name], select[name]');
        for (var i = 0; i < inputs.length; i++) {
            var el = inputs[i];
            if (el.type === 'checkbox') storedValues[el.name] = el.checked ? 'true' : 'false';
            else if (el.multiple)      storedValues[el.name] = getMultiselectValue(el);
            else                       storedValues[el.name] = el.value;
        }
    }

    function collectValues() {
        // Merge stored values from previously visited steps with the current DOM
        var data = {};
        Object.keys(storedValues).forEach(function (k) { data[k] = storedValues[k]; });
        var inputs = document.querySelectorAll('input[name], select[name]');
        for (var i = 0; i < inputs.length; i++) {
            var el = inputs[i];
            if (el.type === 'checkbox') data[el.name] = el.checked ? 'true' : 'false';
            else if (el.multiple)      data[el.name] = getMultiselectValue(el);
            else                       data[el.name] = el.value;
        }
        return data;
    }

    window.submitForm = function () {
        var values    = collectValues();
        var hasErrors = false;

        // Validate the current (final) step — previous steps are trusted via stepValidity
        // since the user could not have advanced past them without passing validation
        formDef.steps.forEach(function (step) {
            if (stepValidity[step.id] === true) return;
            var fields = Array.isArray(step.fields) ? step.fields : (step.fields ? [step.fields] : []);
            fields.forEach(function (def) {
                if (!def.validation) return;
                var errors = validateFieldSync(def, values[def.id] || '');
                setFieldError(def.id, errors);
                if (errors.length > 0) hasErrors = true;
            });
        });

        if (hasErrors) return;

        // Collect fields requiring server-side function validation — current step only
        var fieldsToValidate = [];
        formDef.steps.forEach(function (step) {
            if (stepValidity[step.id] === true) return;
            var fields = Array.isArray(step.fields) ? step.fields : (step.fields ? [step.fields] : []);
            fields.forEach(function (def) {
                if (def.validation && def.validation.functions && def.validation.functions.length > 0) {
                    fieldsToValidate.push(def);
                }
            });
        });

        if (fieldsToValidate.length === 0) {
            doSubmit();
            return;
        }

        var btnSubmit = document.getElementById('btn-submit');
        if (btnSubmit) { btnSubmit.disabled = true; btnSubmit.textContent = 'VALIDATING...'; }

        var remaining = fieldsToValidate.length;

        fieldsToValidate.forEach(function (def) {
            validateFieldFunctions(def.id, values[def.id] || '', function (valid, message) {
                setFieldError(def.id, valid ? [] : [message || 'Validation check failed.']);
                remaining--;
                if (remaining === 0) {
                    if (Object.keys(validationErrors).length === 0) {
                        doSubmit();
                    } else {
                        if (btnSubmit) { btnSubmit.disabled = false; btnSubmit.textContent = 'SUBMIT'; }
                    }
                }
            });
        });
    };

    function doSubmit() {
        var btnSubmit = document.getElementById('btn-submit');
        if (btnSubmit) { btnSubmit.disabled = true; btnSubmit.textContent = 'SUBMITTING...'; }

        fetch('/api/submit', {
            method:  'POST',
            headers: { 'Content-Type': 'application/json' },
            body:    JSON.stringify(collectValues())
        })
        .then(function () { window.close(); })
        .catch(function (err) {
            console.error('Submit error:', err);
            if (btnSubmit) { btnSubmit.disabled = false; btnSubmit.textContent = 'SUBMIT'; }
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

    function getMultiselectValue(el) {
        var selected = [];
        for (var i = 0; i < el.options.length; i++) {
            if (el.options[i].selected) selected.push(el.options[i].value);
        }
        return selected.join(',');
    }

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
