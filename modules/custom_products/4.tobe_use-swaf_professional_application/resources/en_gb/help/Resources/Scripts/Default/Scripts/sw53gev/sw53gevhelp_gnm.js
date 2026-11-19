$('<link>')
	.appendTo($('head'))
	.attr({type: 'text/css', rel: 'stylesheet'})
	.attr('href', 'Content/Resources/Stylesheets/skin/sw53gevhelp_skin.css');

$('<link>')
	.appendTo($('head'))
	.attr({type: 'text/css', rel: 'stylesheet'})
	.attr('href', 'content/resources/stylesheets/skin/sw53gevhelp_skin.css');

$(document).ready(function(){
	$("#header>a").after('<div id="header-title"><p id="product-header-version">Smallworld Geo Network Management</p><p id="product-header-title"></p></div>');
	$("#product-header-title").text(document.title);
});

$(document).ready(function(){
	$("#responsiveHeader>a").after('<div id="responsive-header-title"><p id="product-resp-version">Smallworld Geo Network Management</p><p id="product-resp-title"></p></div>');
	$("#product-resp-title").text(document.title);
});