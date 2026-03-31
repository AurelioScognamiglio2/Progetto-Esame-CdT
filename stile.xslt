<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<xsl:stylesheet
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns="http://www.w3.org/1999/xhtml"
    version="2.0">

    <!-- output html-->
    <xsl:output method="html" encoding="UTF-8" indent="yes"/>

    <!-- TEMPLATE PRINCIPALE -->
    <xsl:template match="/">
        <html>
            <head>
                <title>La Rassegna Settimanale - Edizione Digitale Semplificata</title>
                <meta charset="UTF-8"/>
                <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
                <!-- CSS + JavaScript -->
                <link rel="stylesheet" type="text/css" href="styles.css"/>
                <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
                <script src="script.js"></script>
                <link href="https://fonts.googleapis.com/css2?family=Crimson+Text:ital,wght@0,400;0,600;1,400;1,600&amp;display=swap" rel="stylesheet"/>
            </head>

            <body>
                <!-- HEADER DI NAVIGAZIONE -->
                <header class="main-header">
                    <nav>
                        <a href="#info-section">Informazioni</a>
                        <xsl:for-each select="//tei:TEI">
                            <a href="#{@xml:id}">
                                <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title"/>
                            </a>
                        </xsl:for-each>
                    </nav>
                </header>

                <!-- CONTENUTO PRINCIPALE -->
                <main class="main-content">

                    <!-- SEZIONE INFORMAZIONI GENERALI -->
                    <section id="info-section" class="general-info">
                        <div class="main-logo-container">
                            <img src="immagini/logo.png" alt="Logo Rassegna Settimanale" class="main-logo"/>
                        </div>

                        <!-- INFORMAZIONI SUL DOCUMENTO -->
                        <div id="document-info" class="document-info">
                            <h2>Informazioni sulla codifica</h2>
                            <div class="info-container">
                                <xsl:apply-templates select="/tei:teiCorpus/tei:teiHeader"/>
                            </div>
                        </div>

                        <!-- PERSONE MENZIONATE -->
                        <div id="people-section" class="people-section">
                            <h2>Persone menzionate</h2>
                            <div class="people-grid">
                                <xsl:apply-templates select="//tei:listPerson/tei:person"/>
                            </div>
                        </div>

                        <!-- LUOGHI MENZIONATI -->
                        <div id="places-section" class="places-section">
                            <h2>Luoghi menzionati</h2>
                            <div class="people-grid">
                                <xsl:apply-templates select="//tei:listPlace/tei:place"/>
                            </div>
                        </div>
                    </section>

                    <!-- SEZIONI DEGLI ARTICOLI -->
                    <xsl:for-each select="/tei:teiCorpus/tei:TEI">
                        <section class="article-section" id="{@xml:id}">
                            <article class="document">
                                <!-- HEADER DELL'ARTICOLO con metadati -->
                                <header class="document-header">
                                    <h2><xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title"/></h2>
                                    <div class="article-metadata">
                                        <div class="publication-info">
                                            <div class="publication-info-line">
                                                <strong>Pubblicazione: </strong>
                                                <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:title"/>
                                            </div>
                                            <xsl:if test="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:date">
                                                <div class="publication-info-line">
                                                    <strong>Anno: </strong>
                                                    <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:date"/>
                                                </div>
                                            </xsl:if>
                                            <xsl:if test="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='volume']">
                                                <div class="publication-info-line">
                                                    <strong>Volume: </strong>
                                                    <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='volume']"/>
                                                </div>
                                            </xsl:if>
                                            <xsl:if test="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='issue']">
                                                <div class="publication-info-line">
                                                    <strong>Numero: </strong>
                                                    <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='issue']"/>
                                                </div>
                                            </xsl:if>
                                            <div class="publication-info-line">
                                                <strong>Pagina/e: </strong>
                                                <xsl:choose>
                                                    <xsl:when test="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='page']/@n">
                                                        <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='page']/@n"/>
                                                    </xsl:when>
                                                    <xsl:when test="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='page']/@from and tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='page']/@to">
                                                        <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='page']/@from"/>
                                                        <xsl:text>-</xsl:text>
                                                        <xsl:value-of select="tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:biblScope[@unit='page']/@to"/>
                                                    </xsl:when>
                                                </xsl:choose>
                                            </div>
                                            <div class="publication-info-line">
                                                <strong>Fonte digitale: </strong>
                                                <a href="{tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:bibl/tei:edition/tei:ref/@target}" target="_blank">
                                                    Visualizza PDF originale
                                                </a>
                                            </div>
                                        </div>
                                    </div>
                                </header>

                                <!-- CONTENUTO DEL DOCUMENTO -->
                                <div class="document-content">
                                    <div class="facsimile-column">
                                        <xsl:apply-templates select="tei:facsimile"/>
                                    </div>
                                    <div class="text-column">
                                        <xsl:apply-templates select="tei:text"/>
                                    </div>
                                </div>
                            </article>
                        </section>
                    </xsl:for-each>
                </main>

                <!-- PANNELLO ANNOTAZIONI (mantenuto) -->
                <div class="bottom-controls">
                     <button class="button-33" id="annotation-fab">Evidenzia</button>
                     <button class="button-33" id="reset-fab">Ripristina</button>
                </div>
               
                <div id="annotation-panel" class="hidden">
                    <div class="panel-header">
                        <h3>Strumenti di evidenziazione</h3>
                        <button class="close-panel">×</button>
                    </div>
                    <div class="panel-content">
                        <button class="tool-btn" data-type="persName">Nomi</button>
                        <button class="tool-btn" data-type="placeName">Luoghi</button>
                        <button class="tool-btn" data-type="date">Date</button>
                        <button class="tool-btn" data-type="orgName">Istituzioni</button>
                        <button class="tool-btn" data-type="foreign">Termini stranieri</button>
                    </div>
                </div>
            </body>
        </html>
    </xsl:template>

    <!-- TEMPLATES PER METADATI, PERSONE, LUOGHI -->
    <xsl:template match="/tei:teiCorpus/tei:teiHeader">
    <div class="document-metadata">

        <div class="metadata-column">
            <h3>Edizione</h3>
            <p><xsl:value-of select="tei:fileDesc/tei:editionStmt/tei:edition"/></p>
            <xsl:for-each select="tei:fileDesc/tei:editionStmt/tei:respStmt">
                <p><strong><xsl:value-of select="tei:resp"/></strong><xsl:text> </xsl:text><xsl:value-of select="tei:persName"/></p>
            </xsl:for-each>
        </div>

        <div class="metadata-column">
            <h3>Pubblicazione</h3>
            <p><strong>Editore:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:publicationStmt/tei:publisher"/></p>
            <p><strong>Luogo:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:publicationStmt/tei:pubPlace"/></p>
            <p><strong>Data:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:publicationStmt/tei:date/@when"/></p>
            <p><strong>Disponibilità:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:publicationStmt/tei:availability/tei:p"/></p>
        </div>

        <div class="metadata-column">
            <h3>Fonte originale</h3>
            <p><strong>Titolo:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:title[@level='j']"/></p>
            <p><strong>Data:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:date/@when"/></p>
            <p><strong>Editore:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:publisher[1]"/></p>
            <p><strong>Luogo:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:pubPlace"/></p>
            <xsl:for-each select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:respStmt[tei:persName]">
                <p><strong><xsl:value-of select="tei:resp"/>:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:persName"/></p>
            </xsl:for-each>
            <p><strong>Lingua:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:profileDesc/tei:langUsage/tei:language"/></p>
            <p><strong>Note:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:note[1]"/></p>
        </div>

        <div class="metadata-column">
            <h3>Pubblicazione digitale</h3>
            <p><strong>Editore:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:publisher[2]"/></p>
            <p><strong>Curatore:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:editor"/></p>
            <xsl:for-each select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:respStmt[tei:orgName]">
                <p><strong><xsl:value-of select="tei:resp"/>:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:orgName"/></p>
            </xsl:for-each>
            <p><strong>Link:</strong><xsl:text> </xsl:text>
                <a href="{tei:fileDesc/tei:sourceDesc/tei:bibl/tei:ref/@target}">
                    <xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:ref"/>
                </a>
            </p>
            <p><strong>Finanziatori:</strong><xsl:text> </xsl:text>
                <xsl:for-each select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:funder">
                    <xsl:value-of select="."/><xsl:if test="position() != last()">, </xsl:if>
                </xsl:for-each>
            </p>
            <p><strong>Lingua:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:profileDesc/tei:langUsage/tei:language"/></p>
            <p><strong>Note:</strong><xsl:text> </xsl:text><xsl:value-of select="tei:fileDesc/tei:sourceDesc/tei:bibl/tei:note[2]"/></p>
        </div>

    </div>
    </xsl:template>

    <xsl:template match="tei:person">
        <div class="person-card" id="{@xml:id}">
            <h3><xsl:value-of select="tei:persName"/></h3>
            <div class="person-details">
                <xsl:if test="tei:birth"><p><strong>Nascita: </strong> <xsl:value-of select="tei:birth/tei:date"/>, <xsl:value-of select="tei:birth/tei:placeName"/></p></xsl:if>
                <xsl:if test="tei:death"><p><strong>Morte: </strong> <xsl:value-of select="tei:death/tei:date"/>, <xsl:value-of select="tei:death/tei:placeName"/></p></xsl:if>
                <xsl:if test="tei:occupation"><p><strong>Occupazione: </strong> <xsl:value-of select="tei:occupation"/></p></xsl:if>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="tei:place">
        <div class="person-card" id="{@xml:id}">
            <h3><xsl:value-of select="tei:placeName"/></h3>
            <div class="person-details">
                <xsl:if test="tei:country"><p><strong>Paese: </strong> <xsl:value-of select="tei:country"/></p></xsl:if>
                <xsl:if test="tei:desc"><p><strong>Descrizione: </strong> <xsl:value-of select="tei:desc"/></p></xsl:if>
            </div>
        </div>
    </xsl:template>

    <!-- TEMPLATES PER FACSIMILE E TESTO -->
    <xsl:template match="tei:facsimile">
        <div class="facsimile-container">
            <xsl:for-each select="tei:surface">
                <div class="page-facsimile" id="facsimile-{@xml:id}">
                    <img src="{tei:graphic/@url}" alt="Facsimile page" class="facsimile-image" width="{substring-before(tei:graphic/@width, 'px')}" height="{substring-before(tei:graphic/@height, 'px')}"/>
                    <svg class="overlay" xmlns="http://www.w3.org/2000/svg" viewBox="0,0,{substring-before(tei:graphic/@width, 'px')},{substring-before(tei:graphic/@height, 'px')}">
                        <xsl:for-each select="tei:zone">
                            <rect x="{@ulx}" y="{@uly}" width="{@lrx - @ulx}" height="{@lry - @uly}" class="{translate(@corresp, '#', '')}"/>
                        </xsl:for-each>
                    </svg>
                </div>
            </xsl:for-each>
        </div>
    </xsl:template>

    <xsl:template match="tei:text">
        <div class="text-container">
            <xsl:apply-templates select="tei:body"/>
        </div>
    </xsl:template>
    
    <xsl:template match="tei:body">
        <div class="article-body">
            <xsl:apply-templates/>
        </div>
    </xsl:template>

    <xsl:template match="tei:div">
        <div class="text-div" id="{@xml:id}">
            <xsl:apply-templates/>
        </div>
    </xsl:template>

    <xsl:template match="tei:head">
        <h3 class="article-title" id="{@xml:id}">
            <xsl:apply-templates/>
        </h3>
    </xsl:template>

   <xsl:template match="tei:p">
  <p id="{@xml:id}" class="text-paragraph">
    <xsl:apply-templates select="." mode="open"/>
    <xsl:apply-templates/>
    <xsl:apply-templates select="." mode="close"/>
  </p>
</xsl:template>

<xsl:template match="tei:opener">
  <div class="opener">
    <xsl:apply-templates/>
  </div>
</xsl:template>



<xsl:template match="tei:lb">
  <!-- Chiudi la riga precedente (se aperta) -->
  
<xsl:text disable-output-escaping="yes"><![CDATA[</span><br/>]]></xsl:text>

  <!-- Apri una nuova riga -->
  <xsl:text disable-output-escaping="yes"><![CDATA[<span class="text-line" id="]]></xsl:text>
  <xsl:value-of select="@xml:id"/>
  <xsl:text disable-output-escaping="yes"><![CDATA[">]]></xsl:text>

  <!-- Se break="no", aggiungi un trattino -->
  <xsl:if test="@break='no'">-</xsl:if>
</xsl:template>

<xsl:template match="tei:p" mode="open">
  <xsl:text disable-output-escaping="yes"><![CDATA[<span class="text-line" id="]]></xsl:text>
  <xsl:value-of select="@xml:id"/>   <!-- usa l'ID del <p>, non del primo <lb> -->
  <xsl:text disable-output-escaping="yes"><![CDATA[">]]></xsl:text>
</xsl:template>

<xsl:template match="tei:p" mode="close">
  <xsl:text disable-output-escaping="yes"><![CDATA[</span>]]></xsl:text>
</xsl:template>


    <xsl:template match="tei:pb">
        <div class="page-break" id="{@xml:id}">
            <span class="page-number">Pagina <xsl:value-of select="@n"/></span>
        </div>
    </xsl:template>
    
    <xsl:template match="tei:cb">
        <div class="column-break" id="{@xml:id}"></div>
    </xsl:template>

    <!-- TEMPLATES PER ELEMENTI INLINE -->
    <xsl:template match="tei:persName | tei:placeName | tei:date | tei:orgName | tei:foreign">
    <span class="entity {local-name()}" id="{@xml:id}">
        <xsl:if test="@ref">
            <xsl:attribute name="data-ref" select="@ref"/>
        </xsl:if>
        <xsl:if test="@corresp">
            <xsl:attribute name="data-ref" select="@corresp"/>
        </xsl:if>
        <xsl:apply-templates/>
    </span>
    </xsl:template>

    <xsl:template match="tei:hi">
        <i id="{@xml:id}"><xsl:apply-templates/></i>
    </xsl:template>

</xsl:stylesheet>