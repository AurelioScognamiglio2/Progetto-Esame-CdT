$(document).ready(function() {
    initializeNavigation();
    setupTextLines();
    initializeHighlighting();
    setupAnnotationPanel();
    setupZoneHighlighting();
    setupFormWork();
    setupReferences();
    setupQuotes();
    setupEntityLinks();
    setupColumnBreaks();

    $('a[href^="#"]').not('.entity-link, .note-ref').on('click', function(event) {
        event.preventDefault();
        var target = $(this.hash);
        if (target.length) {
            $('html, body').scrollTop(target.offset().top - 70);
        }
    });
    
    setTimeout(resizeZones, 300);
    $(window).on('load', function() {
        resizeZones();
    });
});

// Converte il contenuto TEI in righe di testo cliccabili
function setupTextLines() {
    $('.text-paragraph, .list-item, p, .article-body > *, .text-column > *, .tei-list li, li').each(function() {
        const container = $(this);
        
        if (container.hasClass('processed-lines') || container.hasClass('line-break') || container.hasClass('text-line')) {
            return;
        }
        
        container.addClass('processed-lines');
        processContainerLines(container);
    });
    
    $('.column-break, .page-break').each(function() {
        if (!$(this).hasClass('text-line')) {
            $(this).addClass('text-line');
        }
    });
    
    $('.fw').each(function() {
        if (!$(this).hasClass('text-line') && !$(this).hasClass('processed-lines')) {
            $(this).addClass('text-line processed-lines');
        }
    });
}

// Elabora un singolo container dividendolo in righe basandosi sui line breaks TEI
function processContainerLines(container) {
    const lineBreaks = container.find('lb, .line-break');
    
    if (lineBreaks.length === 0) {
        container.addClass('text-line');
        const id = container.attr('id');
        if (!id) {
            container.attr('id', 'line-' + generateUniqueId());
        }
        return;
    }
    
    const containerId = container.attr('id') || 'container-' + generateUniqueId();
    const originalContent = container.html();
    const tempContainer = $('<div>').html(originalContent);
    
    let lineNumber = 1;
    tempContainer.find('lb, .line-break').each(function() {
        const lb = $(this);
        // Il nuovo ID della linea (se non esiste, lo generiamo)
        const lbId = lb.attr('id') || `${containerId}-lb-${lineNumber}`;
        
        // Se l'attributo data-break==="no", allora mettiamo un trattino
        let markerHtml = `<span class="line-marker" data-line-id="${lbId}"></span>`;
        if (lb.attr('data-break') === 'no') {
            markerHtml = '-' + markerHtml;
        }
        
        lb.before(markerHtml);
        lineNumber++;
    });
    
    const htmlWithMarkers = tempContainer.html();

    // dividiamo lo span che abbiamo inserito: <span class="line-marker"…></span>
    const parts = htmlWithMarkers.split(/<span class="line-marker"[^>]*><\/span>/);
    
    container.empty();
    
    parts.forEach((part, index) => {
        if (part.trim()) {
            // Cerchiamo l'ID del <span class="line-break"> o del <lb> (se presente) nella parte di HTML
            const lbMatch = part.match(/<(?:lb|span[^>]*class="line-break"[^>]*)\s+id="([^"]+)"/);
            const lineId = lbMatch ? lbMatch[1] : `${containerId}-line-${index + 1}`;
            // Rimuoviamo tutti i tag <lb> e <span class="line-break">...</span>, lasciando intatti eventuali trattini
            const cleanContent = part.replace(/<lb[^>]*>|<span[^>]*class="line-break"[^>]*><\/span>/g, '');
            const line = $(`<div class="text-line" id="${lineId}">${cleanContent}</div>`);
            container.append(line);
        }
    });
    
    container.removeClass('text-paragraph list-item');
}

// Genera ID univoci per elementi che non ne hanno uno
let idCounter = 0;
function generateUniqueId() {
    return 'gen-' + Date.now() + '-' + (idCounter++);
}

// Gestisce il click tra elementi di testo e zone SVG del facsimile
function setupZoneHighlighting() {
    $('svg rect').css('pointer-events', 'auto');
    
    $(document).on('click', 'svg rect', function(e) {
        e.stopPropagation();
        
        const rectClass = $(this).attr('class');
        if (!rectClass) return;
        
        const targetElement = findElementById(rectClass);
        
        if (targetElement.length) {
            $('svg rect.selected').removeClass('selected');
            $('.highlight-text').removeClass('highlight-text');
            
            $(this).addClass('selected');
            targetElement.addClass('highlight-text');
            
            scrollToElement(targetElement);
        }
    });
    
    $(document).on('click', '.text-line, .fw, .article-title, .column-break, .page-break', function(e) {
        if ($(e.target).hasClass('note-ref') || $(e.target).closest('.note-ref, .entity-link').length) {
            return;
        }
        
        const elementId = $(this).attr('id');
        if (!elementId) return;
        
        const rect = findRectById(elementId);
        
        if (rect.length) {
            $('svg rect.selected').removeClass('selected');
            $('.highlight-text').removeClass('highlight-text');
            
            $(this).addClass('highlight-text');
            rect.addClass('selected');
            
            scrollToRect(rect);
        }
    });
}

// Trova elemento di testo tramite ID 
function findElementById(id) {
    let element = $(`#${id}`);
    if (!element.length) {
        element = $(`.text-line[id="${id}"]`);
    }
    if (!element.length) {
        element = $(`[id="${id}"]`);
    }
    return element;
}

// Trova rettangolo SVG tramite ID con strategie multiple di ricerca
function findRectById(id) {
    return $(`rect[class="${id}"]`);
}

// Scrolla la pagina per rendere visibile un elemento di testo
function scrollToElement(element) {
    if (!isElementInViewport(element[0])) {
        $('html, body').animate({
            scrollTop: element.offset().top - 100
        }, 300);
    }
}

// Scrolla il container del facsimile per rendere visibile un rettangolo SVG
function scrollToRect(rect) {
    if (!isElementInViewport(rect[0])) {
        const pageContainer = rect.closest('.page-facsimile');
        if (pageContainer.length) {
            const container = pageContainer.closest('.facsimile-container');
            const containerTop = container.offset().top;
            const rectTop = rect.offset().top;
            const scrollTop = container.scrollTop() + (rectTop - containerTop) - 50;
            
            container.animate({
                scrollTop: scrollTop
            }, 300);
        }
    }
}

// Gestisce il menu di navigazione principale e la navigazione tra sezioni
function initializeNavigation() {
    $('#navigation-fab button').on('click', function(event) {
        $('.navigation-dropdown').toggleClass('active');
        event.stopPropagation();
    });
    
    $('.navigation-dropdown').on('click', function(event) {
        event.stopPropagation();
    });
    
    $('.section-link').on('click', function(event) {
        event.preventDefault();
        
        var targetId = $(this).attr('href');
        
        if (targetId === '#document-info' || targetId === '#people-section' || 
            targetId === '#places-section' || targetId === '#glossary-section') {
            
            $('.visible-section').removeClass('visible-section').addClass('hidden-section');
            $('#info-section').removeClass('hidden-section').addClass('visible-section');
            
            setTimeout(function() {
                var target = $(targetId);
                if (target.length) {
                    $('html, body').scrollTop(target.offset().top - 70);
                }
            }, 100);
        } else {
            var sectionId = targetId + '-section';
            
            $('.visible-section').removeClass('visible-section').addClass('hidden-section');
            $(sectionId).removeClass('hidden-section').addClass('visible-section');
            
            $('html, body').scrollTop(0);
        }
        
        $('.navigation-dropdown').removeClass('active');
    });
    
    $('#back-fab button, #forward-fab button').on('click', function() {
        var sections = $('.article-section, #info-section');
        var visibleSection = $('.visible-section');
        var currentIndex = sections.index(visibleSection);
        var newIndex;
        
        if ($(this).parent().attr('id') === 'back-fab') {
            newIndex = (currentIndex - 1 + sections.length) % sections.length;
        } else {
            newIndex = (currentIndex + 1) % sections.length;
        }
        
        visibleSection.removeClass('visible-section').addClass('hidden-section');
        sections.eq(newIndex).removeClass('hidden-section').addClass('visible-section');
        
        $('html, body').scrollTop(0);
    });
}

// Gestisce il pannello di annotazione per evidenziare elementi TEI
function setupAnnotationPanel() {
    $('#annotation-fab').on('click', function() {
        $('#annotation-panel').toggleClass('hidden');
    });
    
    $('.close-panel').on('click', function() {
        $('#annotation-panel').addClass('hidden');
    });
    
    $('#reset-fab').on('click', function() {
        $('.tool-btn').removeClass('active');
        $('.entity, .entity-part').removeClass('highlight');
        $('.quote').removeClass('highlighted');
        
        $('svg rect.selected').removeClass('selected');
        $('.highlight-text').removeClass('highlight-text');
    });
    
    $('.tool-btn').on('click', function() {
        $(this).toggleClass('active');
        updateHighlights();
    });
}

// mette o rimuove evidenziazioni basandosi sui bottoni attivi nel pannello
function updateHighlights() {
    $('.entity, .entity-part').removeClass('highlight');
    $('.quote').removeClass('highlighted');
    
    $('.tool-btn.active').each(function() {
        const type = $(this).data('type');
        if (type) {
            if (type === 'quote') {
                $('.quote').addClass('highlighted');
            } else {
                $(`.entity.${type}, .entity-part.${type}`).addClass('highlight');
            }
        }
    });
}

// Verifica i collegamenti tra elementi di testo e rettangoli SVG
function initializeHighlighting() {
    setTimeout(function() {
        $('.text-line, .fw, .article-title, .column-break, .page-break').each(function() {
            const id = $(this).attr('id');
            if (id) {
                const rect = $(`rect[class="${id}"]`);
                if (rect.length) {
                    console.log(`Collegato elemento ${id} con rettangolo SVG`);
                }
            }
        });
    }, 100);
}

function setupEntityLinks() {
    // Click su entità nel testo (persName, placeName) — apre popup cercando per testo o data-ref
    $(document).on('click', '.entity.persName, .entity.placeName', function(e) {
        e.preventDefault();

        const entityText = $(this).text().trim().replace(/\s+/g, ' ');
        const dataRef = $(this).attr('data-ref');
        let matchedCard = null;

        
        if (dataRef) {
            const refId = dataRef.replace('#', '');
            const byId = $('#' + refId);
            if (byId.hasClass('person-card')) matchedCard = byId;
        }

        if (!matchedCard) {
            $('.person-card h3').each(function() {
                const cardText = $(this).text().trim().replace(/\s+/g, ' ');
                if (entityText.toLowerCase().includes(cardText.toLowerCase()) ||
                    cardText.toLowerCase().includes(entityText.toLowerCase())) {
                    matchedCard = $(this).closest('.person-card');
                    return false;
                }
            });
        }

        if (!matchedCard) return;

        const isPlace = $(this).hasClass('placeName') ||
                        matchedCard.closest('#places-section').length > 0;
        showEntityCard(matchedCard, isPlace ? 'place' : 'person');
    });

    // mantenuto per compatibilità con link espliciti
    $(document).on('click', '.entity-link', function(e) {
        e.preventDefault();
        const targetId = $(this).attr('href');
        if (!targetId) return;
        const targetElement = $(targetId);
        if (!targetElement.length) return;
        if (targetElement.hasClass('person-card')) {
            const isPlace = targetElement.closest('#places-section').length > 0;
            showEntityCard(targetElement, isPlace ? 'place' : 'person');
        }
        else {
            $('html, body').scrollTop(targetElement.offset().top - 100);
        }
    });
}


// Crea e mostra popup con informazioni dettagliate su un'entità
function showEntityCard(element, type) {
    if (!element.length) {
        return;
    }
    
    let title, content, className;
    
    if (type === 'person') {
        title = element.find('h3').text();
        content = element.find('.person-details').html();
        className = 'persName';
    } else if (type === 'place') {
        title = element.find('h3').text();
        content = element.find('.person-details').html();
        className = 'placeName';
    }
    
    // Se il contenuto non è stato trovato nei selettori specifici sopra,
    // usa il contenuto dell'elemento (rimuovendo il titolo h3)
    if (!content) {
        const clonedElement = element.clone();
        clonedElement.find('h3').remove();
        content = clonedElement.html();
    }
    
    // Rimuove eventuali overlay esistenti prima di crearne uno nuovo
    $('.entity-overlay').remove();
    
    const overlay = $(`
        <div class="entity-overlay">
            <div class="entity-card">
                <div class="entity-card-header ${className}">
                    <h3>${title}</h3>
                    <button class="entity-card-close">&times;</button>
                </div>
                <div class="entity-card-body">
                    ${content}
                </div>
            </div>
        </div>
    `);
    
    $('body').append(overlay);
    
    // Gestione chiusura overlay (clic fuori o tasto chiudi)
    overlay.on('click', function(e) {
        if ($(e.target).is('.entity-overlay') || $(e.target).is('.entity-card-close')) {
            overlay.remove();
        }
    });
    
    $('.entity-card-close').on('click', function() {
        overlay.remove();
    });
}

// Gestisce i column break 
function setupColumnBreaks() {
    $('.column-break').each(function() {
        var columnBreak = $(this);
        var div = columnBreak.closest('.text-div');
        
        div.removeClass('no-column').addClass('multi-column');
    });
}

// placeholder per gestione riferimenti
function setupReferences() {
}

// Gestisce evidenziazione delle citazioni tramite pannello annotazioni 
function setupQuotes() {
    $(document).on('click', '.quote-btn', function() {
        $(this).toggleClass('active');
        updateHighlights();
    });
}

// Processa elementi fw (forme work) per intestazioni e piè di pagina, li rende cliccabili con classe text-line 
function setupFormWork() {
    $('.fw').each(function() {
        const fw = $(this);
        const place = fw.attr('place') || '';
        
        const placeClass = place.replace(/\s+/g, '-');
        if (placeClass) {
            fw.addClass(placeClass);
        }
        
        if (!fw.hasClass('text-line')) {
            fw.addClass('text-line');
        }
    });
}

// Verifica se un elemento è visibile nel viewport 
function isElementInViewport(el) {
    if (!el) return false;
    const rect = el.getBoundingClientRect();
    return (
        rect.top >= 0 &&
        rect.left >= 0 &&
        rect.bottom <= (window.innerHeight || document.documentElement.clientHeight) &&
        rect.right <= (window.innerWidth || document.documentElement.clientWidth)
    );
}

// Ridimensiona le zone SVG quando la finestra cambia dimensioni 
function resizeZones() {
    $('.page-facsimile').each(function() {
        const container = $(this);
        const img = container.find('.facsimile-image');
        
        const currentWidth = img.width();
        const originalWidth = parseInt(img.attr('width')) || 1000;
        
        const scale = currentWidth / originalWidth;
        
        const svg = container.find('svg');
        if (svg.length) {
            const originalViewBox = svg.attr('viewBox')?.split(',');
            if (originalViewBox) {
                svg.attr('viewBox', `0,0,${originalViewBox[2]},${originalViewBox[3]}`);
                svg.attr('width', currentWidth);
                svg.attr('height', img.height());
            }
        }
    });
}

$(window).on('resize', function() {
    resizeZones();
});

$(document).on('click', function() {
    $('.navigation-dropdown').removeClass('active');
});
