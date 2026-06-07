PORTNAME=	openra
DISTVERSIONPREFIX=	release-
DISTVERSION=	20250330
CATEGORIES=	games
MASTER_SITES=	https://download.ip2location.com/lite/:ip2location
DISTFILES=	IP2LOCATION-LITE-DB1.IPV6.BIN.ZIP:ip2location

MAINTAINER=	medvidek77@mdvk.cc
COMMENT=	Multiplayer re-envisioning of early RTS games by Westwood Studios
WWW=		https://www.openra.net/

LICENSE=	GPLv3

BUILD_DEPENDS=	dotnet>0:lang/dotnet
LIB_DEPENDS=	libfreetype.so:print/freetype2 \
		libopenal.so:audio/openal-soft \
		libSDL2.so:devel/sdl20 \
		liblua-5.1.so:lang/lua51

USES=		desktop-file-utils gmake lua:51 shared-mime-info

USE_GITHUB=	yes
GH_PROJECT=	OpenRA

NO_ARCH=	yes

MAKE_ENV=	prefix="${PREFIX}" \
		gameinstalldir="${DATADIR}" \
		TARGETPLATFORM=unix-generic \
		DOTNET=dotnet

ALL_TARGET=	all
INSTALL_TARGET=	install install-man install-linux-appdata install-linux-shortcuts

PORTDATA=	*

.include <bsd.port.pre.mk>

post-extract:
	${CP} ${_DISTDIR}/${DISTFILES:C/:.*//:MIP2LOCATION-*} ${WRKSRC}

post-patch:
	${REINPLACE_CMD} -e '/^VERSION/s/=.*/=   ${GH_TAGNAME}/' \
		-e '/^all:/s/$$/ version/' ${WRKSRC}/Makefile
	${REINPLACE_CMD} -e 's/net6\.0/net9.0/g' \
		-e 's|<PropertyGroup>|<PropertyGroup><UseAppHost>false</UseAppHost><Version>1.0.0</Version><InformationalVersion>${DISTVERSIONPREFIX}${DISTVERSION}</InformationalVersion>|1' \
		${WRKSRC}/Directory.Build.props
	${REINPLACE_CMD} -e 's,/usr/local,${LOCALBASE},' \
		${WRKSRC}/configure-system-libraries.sh
	${REINPLACE_CMD} -e 's/-r "$${TARGETPLATFORM}"//g' \
		-e 's/--self-contained true/--self-contained false/g' \
		${WRKSRC}/packaging/functions.sh

post-install:
	${LN} -sf ${LOCALBASE}/lib/libopenal.so ${STAGEDIR}${DATADIR}/libsoft_oal.so
	${LN} -sf ${LOCALBASE}/lib/libopenal.so ${STAGEDIR}${DATADIR}/soft_oal.so
	${LN} -sf ${LOCALBASE}/lib/libfreetype.so ${STAGEDIR}${DATADIR}/libfreetype6.so
	${LN} -sf ${LOCALBASE}/lib/libfreetype.so ${STAGEDIR}${DATADIR}/freetype6.so
	${LN} -sf ${LOCALBASE}/lib/liblua-5.1.so ${STAGEDIR}${DATADIR}/liblua51.so
	${LN} -sf ${LOCALBASE}/lib/liblua-5.1.so ${STAGEDIR}${DATADIR}/lua51.so

.include <bsd.port.post.mk>
