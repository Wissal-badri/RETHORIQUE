"""Génère assets/data/2bac.json (2ème Année Baccalauréat — examen national).

Usage : python tool/gen_2bac.py
"""

import json
import os


def P(t):
    return {"type": "paragraphe", "texte": t}


def ST(t):
    return {"type": "sous_titre", "texte": t}


def EX(t):
    return {"type": "exemple", "texte": t}


def R(t):
    return {"type": "retenir", "texte": t}


def PI(t):
    return {"type": "piege", "texte": t}


def T(entetes, lignes):
    return {"type": "tableau", "entetes": entetes, "lignes": lignes}


def qcm(enonce, options, bonne, explication):
    return {"enonce": enonce, "options": options, "reponse": bonne, "explication": explication}


def vf(enonce, reponse, explication):
    return {"enonce": enonce, "reponse": reponse, "explication": explication}


def trou(enonce, reponse, acceptees, explication):
    return {"enonce": enonce, "reponse": reponse, "acceptees": acceptees, "explication": explication}


def asso(enonce, paires, explication=""):
    return {
        "enonce": enonce,
        "paires": [{"gauche": g, "droite": d} for g, d in paires],
        "explication": explication,
    }


def exo(lid, n, titre, consigne, typ, questions):
    return {
        "id": f"{lid}-ex-{n}",
        "titre": f"Exercice {n} — {titre}",
        "consigne": consigne,
        "type": typ,
        "questions": questions,
    }


def lecon(lid, cat, titre, competence, tags, contenu, exercices, a_valider=False):
    return {
        "id": lid,
        "categorie": cat,
        "titre": titre,
        "niveau": "2ème Bac",
        "aValider": a_valider,
        "competence": competence,
        "tags": tags,
        "contenu": contenu,
        "exercices": exercices,
    }


LECONS = []

# ─────────────────────────────── CANDIDE ───────────────────────────────
lid = "guide-candide"
LECONS.append(lecon(
    lid, "lecture", "Guide Littéraire I — Candide ou l'Optimisme (Voltaire)", "litterature",
    ["candide", "voltaire", "conte_philosophique", "oeuvre_integrale"],
    [
        P("*Candide ou l'Optimisme* (1759) est un **conte philosophique** de Voltaire. À travers le voyage initiatique d'un jeune homme naïf, chassé du château où il a grandi, Voltaire ridiculise la doctrine de l'**optimisme** (« tout est au mieux dans le meilleur des mondes possibles ») et dénonce les maux de son siècle : la guerre, le fanatisme religieux, l'esclavage, l'injustice et la vanité des nobles."),
        ST("Fiche de lecture"),
        T(["Rubrique", "Contenu"], [
            ["Titre", "Candide ou l'Optimisme"],
            ["Auteur", "Voltaire, de son vrai nom François-Marie Arouet (1694 – 1778)"],
            ["Date de parution", "1759 (publié anonymement à Genève)"],
            ["Genre", "Conte philosophique (récit court, merveilleux, à visée argumentative)"],
            ["Mouvement", "Les Lumières (XVIIIᵉ siècle)"],
            ["Composition", "30 chapitres courts aux titres résumés (« Comment… », « Ce qui… »)"],
            ["Cadre spatial", "Westphalie, Hollande, Lisbonne, Cadix, Buenos Aires, Paraguay, Eldorado, Surinam, Paris, Venise, Constantinople"],
            ["Cible", "L'optimisme de Leibniz, vulgarisé par le philosophe Wolff, et son porte-parole Pangloss"],
        ]),
        ST("Biographie — Voltaire"),
        P("Né à Paris en 1694, Voltaire est l'une des grandes figures des **Lumières**. Embastillé deux fois, exilé en Angleterre (1726-1728), il découvre la tolérance et la liberté de pensée anglaises (*Lettres philosophiques*, 1734). Écrivain prolifique (théâtre, poésie, histoire, contes), il s'engage dans des combats contre l'intolérance : l'affaire Calas (1762), le *Traité sur la tolérance* (1763), le *Dictionnaire philosophique* (1764). Installé à **Ferney**, près de la frontière suisse, il y meurt en 1778, quelques semaines après un retour triomphal à Paris."),
        ST("Contexte : pourquoi l'optimisme ?"),
        P("Le philosophe allemand **Leibniz** affirme que Dieu a créé « le meilleur des mondes possibles » : le mal existe, mais il est nécessaire à l'harmonie de l'ensemble. En **1755**, le **tremblement de terre de Lisbonne** fait des dizaines de milliers de morts ; en 1756 commence la **guerre de Sept Ans**. Pour Voltaire, ces catastrophes rendent la doctrine optimiste absurde et même dangereuse, car elle pousse à accepter le mal sans agir."),
        ST("Schéma narratif"),
        T(["Étape", "Contenu", "Chapitres"], [
            ["Situation initiale", "Candide vit heureux au château du baron de Thunder-ten-tronckh en Westphalie ; il écoute les leçons du précepteur Pangloss et aime en secret Cunégonde, la fille du baron.", "1"],
            ["Élément perturbateur", "Surpris en train d'embrasser Cunégonde derrière un paravent, Candide est chassé du château « à grands coups de pied dans le derrière ».", "1"],
            ["Péripéties", "Enrôlé de force chez les Bulgares, Candide découvre la guerre, puis le tremblement de terre et l'autodafé de Lisbonne, le Nouveau Monde, l'Eldorado, l'esclavage à Surinam, la société parisienne, Venise…", "2 à 29"],
            ["Élément de résolution", "Candide rachète et retrouve à Constantinople ses compagnons et Cunégonde, devenue laide ; il l'épouse par honneur.", "29 – 30"],
            ["Situation finale", "La petite société s'installe dans une métairie près de Constantinople. Après la rencontre d'un vieillard turc, Candide conclut : « il faut cultiver notre jardin ».", "30"],
        ]),
        ST("Résumé par grandes étapes"),
        P("**1. Le paradis perdu (ch. 1)** — Au château de Westphalie, Pangloss enseigne la « métaphysico-théologo-cosmolonigologie » et prouve que tout est au mieux. Candide est chassé pour un baiser."),
        P("**2. La guerre et la Hollande (ch. 2 à 4)** — Enrôlé chez les Bulgares, Candide assiste à une « boucherie héroïque » entre Bulgares et Abares. Réfugié en Hollande, il est secouru par l'anabaptiste Jacques et retrouve Pangloss, défiguré par la vérole, qui lui apprend le massacre de la famille du baron."),
        P("**3. Lisbonne (ch. 5 et 6)** — Jacques se noie dans une tempête ; à Lisbonne, Candide et Pangloss vivent le tremblement de terre. Pour éviter de nouvelles secousses, l'Inquisition organise un **autodafé** : Pangloss est pendu, Candide fessé."),
        P("**4. Les retrouvailles et la fuite (ch. 7 à 10)** — Une vieille femme soigne Candide et le conduit à Cunégonde, qui a survécu et que se disputent un juif, don Issacar, et le Grand Inquisiteur. Candide les tue tous deux et s'enfuit avec Cunégonde et la vieille vers Cadix."),
        P("**5. Le Nouveau Monde (ch. 11 à 16)** — La vieille raconte ses malheurs. À Buenos Aires, le gouverneur s'éprend de Cunégonde ; Candide fuit avec son valet **Cacambo** vers le Paraguay des jésuites, où il blesse le frère de Cunégonde, devenu commandant jésuite. Chez les Oreillons, il échappe de peu à la mort."),
        P("**6. L'Eldorado (ch. 17 et 18)** — Candide et Cacambo découvrent l'**Eldorado**, pays utopique où l'or n'a pas de valeur, où règnent la paix, la tolérance, la science et une religion sans prêtres ni querelles. Candide le quitte pourtant pour retrouver Cunégonde, emportant des moutons chargés d'or."),
        P("**7. Surinam et le retour en Europe (ch. 19 à 24)** — À Surinam, Candide rencontre un **esclave noir mutilé** : « C'est à ce prix que vous mangez du sucre en Europe. » Il commence à renoncer à l'optimisme et voyage avec **Martin**, philosophe pessimiste. À Paris, il est dupé et volé ; à Portsmouth, il voit fusiller un amiral « pour encourager les autres »."),
        P("**8. Venise et Constantinople (ch. 25 à 30)** — À Venise, chez le sénateur **Pococurante**, Candide découvre l'ennui d'un homme blasé. Il retrouve Cacambo, rachète Pangloss et le frère de Cunégonde, galériens, puis Cunégonde elle-même. Établis dans une métairie, ils s'ennuient jusqu'à ce qu'un vieillard turc leur enseigne que « le travail éloigne de nous trois grands maux, l'ennui, le vice et le besoin »."),
        ST("Les personnages"),
        T(["Personnage", "Rôle et signification"], [
            ["Candide", "Héros naïf et bon (son nom vient du latin *candidus*, « blanc, pur »). Il passe de l'optimisme aveugle à une sagesse pratique : c'est un roman d'apprentissage."],
            ["Pangloss", "Précepteur et philosophe optimiste (*pan* = tout, *glossa* = langue : « celui qui parle de tout »). Caricature de Leibniz : malgré tous ses malheurs, il ne renonce jamais à sa doctrine."],
            ["Cunégonde", "Fille du baron, objet de la quête amoureuse de Candide. Belle au début, elle devient laide et acariâtre : l'idéal s'effondre."],
            ["Martin", "Savant pessimiste, contrepoint de Pangloss. Il pense que l'homme est né pour vivre « dans les convulsions de l'inquiétude ou dans la léthargie de l'ennui »."],
            ["Cacambo", "Valet fidèle, débrouillard et pragmatique ; il sauve souvent Candide."],
            ["La vieille", "Fille d'un pape et d'une princesse, elle a connu les pires malheurs ; son récit montre que la souffrance est universelle."],
            ["Le vieillard turc", "Sage qui cultive son jardin avec ses enfants sans se soucier de la politique : il inspire la conclusion du conte."],
            ["Jacques l'anabaptiste", "Homme bon et généreux, il se noie en voulant sauver un matelot ingrat : la bonté n'est pas récompensée."],
        ]),
        ST("Les thèmes et les cibles de la satire"),
        T(["Thème", "Ce que Voltaire dénonce", "Passage clé"], [
            ["La philosophie optimiste", "Un système abstrait qui justifie le mal au lieu de le combattre", "Ch. 1, 5, 30 (Pangloss)"],
            ["La guerre", "Une « boucherie héroïque » glorifiée par les rois", "Ch. 3"],
            ["Le fanatisme religieux", "L'Inquisition, l'autodafé, l'hypocrisie des jésuites", "Ch. 6, 14 – 15"],
            ["L'esclavage", "L'exploitation des Noirs dans les colonies au profit du commerce européen", "Ch. 19 (le nègre de Surinam)"],
            ["La noblesse", "L'orgueil absurde des quartiers de noblesse (le baron refuse le mariage)", "Ch. 1, 15, 30"],
            ["L'argent et la société", "La cupidité, la corruption, les escroqueries parisiennes", "Ch. 19, 22"],
            ["L'utopie", "Un monde idéal (Eldorado) qui reste inaccessible et immobile", "Ch. 17 – 18"],
            ["Le travail", "La seule réponse raisonnable au mal : agir concrètement", "Ch. 30"],
        ]),
        ST("Les procédés de l'ironie voltairienne"),
        T(["Procédé", "Définition", "Exemple dans Candide"], [
            ["Antiphrase", "Dire le contraire de ce que l'on pense", "« Rien n'était si beau, si leste, si brillant, si bien ordonné que les deux armées » (ch. 3)"],
            ["Oxymore", "Associer deux termes contradictoires", "« boucherie héroïque » (ch. 3)"],
            ["Euphémisme", "Atténuer une réalité choquante", "L'autodafé présenté comme « un beau » remède contre les tremblements de terre (ch. 6)"],
            ["Fausse logique", "Un raisonnement absurde présenté comme rigoureux", "« les nez ont été faits pour porter des lunettes » (Pangloss, ch. 1)"],
            ["Naïveté du héros", "Le regard étonné de Candide révèle l'absurdité du monde", "Candide « tremblait comme un philosophe » pendant la bataille (ch. 3)"],
            ["Accumulation et rythme rapide", "Les catastrophes s'enchaînent en quelques lignes", "Les malheurs de la vieille (ch. 11 – 12)"],
        ]),
        R("**Le sens de la fin :** « Il faut cultiver notre jardin » signifie qu'il faut renoncer aux grands systèmes métaphysiques et agir concrètement, par le travail et en commun, pour rendre la vie supportable. Ce n'est ni de l'optimisme naïf (Pangloss) ni du pessimisme stérile (Martin), mais un **humanisme de l'action**."),
        ST("Citations essentielles"),
        T(["Citation", "Contexte et intérêt"], [
            ["« Tout est au mieux dans le meilleur des mondes possibles. »", "Leitmotiv de Pangloss, répété ironiquement tout au long du conte"],
            ["« Rien n'était si beau, si leste, si brillant, si bien ordonné que les deux armées. »", "Ch. 3 : ouverture ironique de la scène de bataille"],
            ["« C'est à ce prix que vous mangez du sucre en Europe. »", "Ch. 19 : dénonciation directe de l'esclavage"],
            ["« Qu'est-ce qu'optimisme ? — C'est la rage de soutenir que tout est bien quand on est mal. »", "Ch. 19 : Candide commence à rejeter la doctrine"],
            ["« Le travail éloigne de nous trois grands maux, l'ennui, le vice et le besoin. »", "Ch. 30 : leçon du vieillard turc"],
            ["« Cela est bien dit, mais il faut cultiver notre jardin. »", "Ch. 30 : dernière phrase, morale du conte"],
        ]),
        PI("**Piège fréquent :** ne confondez pas *Candide* avec un roman réaliste. Les voyages invraisemblables, les résurrections (Pangloss, le baron) et l'Eldorado montrent qu'il s'agit d'un **conte** : le merveilleux est au service de la démonstration philosophique."),
    ],
    [
        exo(lid, 1, "Questions de compréhension", "Choisissez la bonne réponse.", "qcm", [
            qcm("À quel genre appartient *Candide* ?", ["Un roman réaliste", "Un conte philosophique", "Une tragédie classique", "Une autobiographie"], 1, "Candide est un conte philosophique : récit court, merveilleux et invraisemblable, mis au service d'une réflexion critique."),
            qcm("Quelle doctrine Voltaire critique-t-il à travers Pangloss ?", ["Le stoïcisme", "Le pessimisme", "L'optimisme de Leibniz", "Le matérialisme"], 2, "Pangloss caricature l'optimisme de Leibniz : « tout est au mieux dans le meilleur des mondes possibles »."),
            qcm("Pourquoi Candide est-il chassé du château ?", ["Il a volé de l'or au baron", "Il a été surpris en train d'embrasser Cunégonde", "Il a insulté Pangloss", "Il a déserté l'armée bulgare"], 1, "Au chapitre 1, le baron le chasse après l'avoir vu embrasser Cunégonde derrière un paravent."),
            qcm("Quelle catastrophe historique de 1755 est évoquée dans le conte ?", ["La peste de Marseille", "Le tremblement de terre de Lisbonne", "L'incendie de Londres", "L'éruption du Vésuve"], 1, "Le tremblement de terre de Lisbonne (1755) a profondément ébranlé la confiance dans l'optimisme."),
            qcm("Quel personnage s'oppose à Pangloss par son pessimisme ?", ["Cacambo", "Martin", "Le vieillard turc", "Jacques"], 1, "Martin, savant pessimiste rencontré à Surinam, pense que le mal domine le monde."),
            qcm("Que signifie la formule finale « il faut cultiver notre jardin » ?", ["Il faut devenir agriculteur", "Il faut agir concrètement et travailler au lieu de philosopher dans le vide", "Il faut fuir la société", "Il faut accepter le mal sans rien faire"], 1, "C'est une morale de l'action : le travail en commun rend la vie supportable."),
        ]),
        exo(lid, 2, "Les procédés de l'ironie", "Associez chaque exemple au procédé ironique utilisé.", "association", [
            asso("Associez chaque citation à son procédé.", [
                ("« boucherie héroïque »", "Oxymore"),
                ("« Rien n'était si beau, si leste, si brillant… que les deux armées »", "Antiphrase"),
                ("« les nez ont été faits pour porter des lunettes »", "Raisonnement faussement logique"),
                ("Un autodafé « pour empêcher la terre de trembler »", "Satire du fanatisme par l'absurde"),
            ], "L'ironie voltairienne repose sur le décalage entre ce qui est dit et ce qu'il faut comprendre."),
        ]),
        exo(lid, 3, "Vrai ou faux sur l'œuvre", "Indiquez si chaque affirmation est vraie ou fausse.", "vrai_faux", [
            vf("L'Eldorado est un pays où l'or n'a aucune valeur.", True, "Les enfants y jouent avec des pierres précieuses : l'Eldorado est une utopie où l'avidité n'existe pas."),
            vf("Candide reste dans l'Eldorado jusqu'à la fin du conte.", False, "Il quitte l'Eldorado pour retrouver Cunégonde et montrer sa richesse : l'utopie reste un modèle inaccessible."),
            vf("À la fin, Cunégonde est devenue laide.", True, "Candide l'épouse malgré tout, par honneur : l'idéal amoureux s'est effondré."),
            vf("Pangloss finit par renoncer complètement à l'optimisme.", False, "Il continue de soutenir sa doctrine « parce qu'il l'avait une fois soutenu », même s'il n'y croit plus."),
        ]),
        exo(lid, 4, "Personnages", "Associez chaque personnage à sa fonction dans le conte.", "association", [
            asso("Associez chaque personnage à son rôle.", [
                ("Pangloss", "Philosophe optimiste, caricature de Leibniz"),
                ("Martin", "Savant pessimiste, compagnon de voyage"),
                ("Cacambo", "Valet fidèle et débrouillard"),
                ("Le vieillard turc", "Sage qui inspire la morale du travail"),
                ("La vieille", "Narratrice de malheurs extraordinaires"),
            ]),
        ]),
    ],
))

# ─────────────────────────────── LE PÈRE GORIOT ───────────────────────────────
lid = "guide-goriot"
LECONS.append(lecon(
    lid, "lecture", "Guide Littéraire II — Le Père Goriot (Honoré de Balzac)", "litterature",
    ["pere_goriot", "balzac", "roman_realiste", "oeuvre_integrale"],
    [
        P("*Le Père Goriot* (1835) est l'un des romans les plus célèbres de **La Comédie humaine**. Dans une pension misérable du Quartier latin, Balzac croise deux destins : celui d'un vieux père qui se ruine par amour pour ses filles ingrates, et celui d'un jeune provincial ambitieux, **Eugène de Rastignac**, qui découvre la loi impitoyable de la société parisienne : l'argent et la réussite à tout prix."),
        ST("Fiche de lecture"),
        T(["Rubrique", "Contenu"], [
            ["Titre", "Le Père Goriot"],
            ["Auteur", "Honoré de Balzac (1799 – 1850)"],
            ["Date de parution", "1834 – 1835 (en feuilleton dans la *Revue de Paris*, puis en volume)"],
            ["Genre", "Roman réaliste"],
            ["Mouvement", "Réalisme (XIXᵉ siècle)"],
            ["Ensemble", "La Comédie humaine — « Scènes de la vie privée »"],
            ["Cadre", "Paris, fin 1819 – début 1820 : la pension Vauquer (rue Neuve-Sainte-Geneviève) et le faubourg Saint-Germain"],
            ["Composition", "Quatre parties : « Une pension bourgeoise », « L'entrée dans le monde », « Trompe-la-Mort », « La mort du père »"],
        ]),
        ST("Biographie — Balzac"),
        P("Né à Tours en 1799, Honoré de Balzac fait des études de droit avant de se consacrer à l'écriture. Ruiné par des entreprises d'imprimerie, il écrit énormément, souvent la nuit, pour payer ses dettes. À partir de 1834, il imagine de relier ses romans par le **retour des personnages** : c'est la naissance de **La Comédie humaine**, vaste fresque de près de cent œuvres où il veut faire « concurrence à l'état civil ». Il épouse en 1850 Mme Hanska, avec qui il a longtemps correspondu, et meurt la même année à Paris."),
        ST("Schéma narratif"),
        T(["Étape", "Contenu"], [
            ["Situation initiale", "À la pension Vauquer vivent des pensionnaires modestes, dont Goriot, ancien vermicellier enrichi, objet des moqueries, et Rastignac, étudiant en droit venu d'Angoulême."],
            ["Élément perturbateur", "Rastignac découvre que les deux belles dames qui rendent visite à Goriot sont ses filles, Anastasie de Restaud et Delphine de Nucingen, mariées dans la haute société."],
            ["Péripéties", "Introduit dans le monde par sa cousine Mme de Beauséant, Rastignac devient l'amant de Delphine ; Vautrin lui propose un pacte criminel ; Vautrin est arrêté ; les filles de Goriot lui soutirent ses derniers sous."],
            ["Dénouement", "Goriot meurt abandonné de ses filles, veillé par Rastignac et Bianchon, qui paient son enterrement."],
            ["Situation finale", "Du haut du cimetière du Père-Lachaise, Rastignac défie Paris : « À nous deux maintenant ! »"],
        ]),
        ST("Résumé des quatre parties"),
        P("**1. Une pension bourgeoise** — Longue description de la pension Vauquer et de ses habitants : la veuve Vauquer, Vautrin, Victorine Taillefer, Mlle Michonneau, Poiret, Bianchon, Rastignac et le « père Goriot », que tous méprisent car il s'appauvrit d'année en année. Rastignac, qui a été reçu chez la comtesse de Restaud, comprend qu'elle est la fille de Goriot."),
        P("**2. L'entrée dans le monde** — Rastignac sollicite sa cousine, la vicomtesse de **Beauséant**, qui lui enseigne le cynisme mondain : « Frappez sans pitié, vous serez craint. » Il demande de l'argent à sa famille pour paraître dans le monde et se fait présenter à **Delphine de Nucingen**."),
        P("**3. Trompe-la-Mort** — **Vautrin** propose à Rastignac un marché : il fera tuer en duel le frère de Victorine Taillefer pour que la jeune fille hérite, et Rastignac l'épousera. Rastignac hésite. Le duel a lieu, mais Vautrin, dénoncé par Mlle Michonneau, est arrêté : c'est **Jacques Collin**, dit « Trompe-la-Mort », forçat évadé."),
        P("**4. La mort du père** — Goriot s'épuise pour payer les dettes de ses filles, qui se disputent devant lui. Frappé d'apoplexie, il agonise en réclamant Anastasie et Delphine, qui ne viennent pas. Seuls Rastignac et Bianchon assistent à sa mort et à son enterrement. Rastignac, ayant « enterré sa dernière larme de jeune homme », lance son défi à la société."),
        ST("Les personnages"),
        T(["Personnage", "Portrait et rôle"], [
            ["Jean-Joachim Goriot", "Ancien vermicellier enrichi pendant la Révolution. Il a tout donné à ses filles. Balzac le nomme le « Christ de la paternité » : son amour paternel est absolu et le conduit à la ruine."],
            ["Eugène de Rastignac", "Jeune noble pauvre d'Angoulême, étudiant en droit. Partagé entre la morale et l'ambition, il fait son apprentissage de la société : c'est un roman d'initiation."],
            ["Vautrin (Jacques Collin)", "Pensionnaire mystérieux et cynique, forçat évadé surnommé « Trompe-la-Mort ». Il incarne la révolte contre la société et tente Rastignac."],
            ["Anastasie de Restaud", "Fille aînée de Goriot, mariée à un comte. Elle se ruine pour son amant, Maxime de Trailles."],
            ["Delphine de Nucingen", "Fille cadette de Goriot, épouse d'un riche banquier. Elle devient la maîtresse de Rastignac."],
            ["Mme de Beauséant", "Vicomtesse, cousine de Rastignac. Abandonnée par son amant, elle quitte Paris après lui avoir enseigné les règles du monde."],
            ["Mme Vauquer", "Propriétaire de la pension, avare et intéressée ; son physique ressemble à sa maison."],
            ["Bianchon", "Étudiant en médecine, ami fidèle de Rastignac ; il soigne Goriot jusqu'à la fin."],
        ]),
        ST("Les thèmes majeurs"),
        T(["Thème", "Explication"], [
            ["La paternité", "L'amour excessif de Goriot devient une passion destructrice ; ses filles le traitent comme une source d'argent."],
            ["L'argent", "Il gouverne toutes les relations : mariages, amours, amitiés. « L'argent, c'est la vie », dit Goriot mourant."],
            ["L'ambition et l'initiation", "Rastignac apprend trois leçons : celle de Mme de Beauséant (le cynisme mondain), celle de Vautrin (le crime) et celle de Goriot (le malheur de la bonté)."],
            ["La société parisienne", "Opposition entre le monde misérable de la pension et le luxe du faubourg Saint-Germain ; Paris est un « océan de boue »."],
            ["Le déterminisme du milieu", "Les lieux expliquent les personnages : la pension Vauquer reflète la misère morale de ses habitants."],
        ]),
        ST("L'esthétique réaliste de Balzac"),
        T(["Procédé", "Exemple dans Le Père Goriot"], [
            ["Description minutieuse en ouverture", "Le roman s'ouvre sur une description de plusieurs pages du quartier, de la pension et de la salle à manger"],
            ["Correspondance lieu / personnage", "« Toute sa personne explique la pension, comme la pension implique sa personne » (Mme Vauquer)"],
            ["Ancrage historique précis", "L'action commence en 1819, sous la Restauration"],
            ["Narrateur omniscient", "Le narrateur connaît le passé et les pensées des personnages et intervient pour commenter"],
            ["Retour des personnages", "Rastignac, Vautrin, Bianchon ou Nucingen réapparaissent dans d'autres romans de La Comédie humaine"],
        ]),
        R("**À retenir :** Le roman est construit sur le **parallèle** entre la déchéance de Goriot et l'ascension de Rastignac. La mort du père marque la fin de l'innocence de Rastignac : il choisit de conquérir la société dont il a compris les règles."),
        ST("Citations essentielles"),
        T(["Citation", "Contexte et intérêt"], [
            ["« All is true. »", "Formule placée en tête du roman : Balzac revendique la vérité de son récit"],
            ["« Toute sa personne explique la pension, comme la pension implique sa personne. »", "Portrait de Mme Vauquer : correspondance entre le personnage et le milieu"],
            ["« Frappez sans pitié, vous serez craint. »", "Leçon de cynisme de Mme de Beauséant à Rastignac"],
            ["« Il n'y a pas de principes, il n'y a que des événements ; il n'y a pas de lois, il n'y a que des circonstances. »", "Vautrin expose sa morale à Rastignac"],
            ["« À nous deux maintenant ! »", "Dernière réplique de Rastignac, défi lancé à Paris depuis le Père-Lachaise"],
        ]),
        PI("**Piège fréquent :** le personnage principal n'est pas seulement Goriot. Rastignac est le **fil conducteur** du roman : c'est par ses yeux que le lecteur découvre la pension et le monde."),
    ],
    [
        exo(lid, 1, "Questions de compréhension", "Choisissez la bonne réponse.", "qcm", [
            qcm("À quel mouvement littéraire appartient *Le Père Goriot* ?", ["Le romantisme", "Le réalisme", "Le classicisme", "Le surréalisme"], 1, "Balzac est l'un des fondateurs du roman réaliste : il représente fidèlement la société de son temps."),
            qcm("Quelle était la profession de Goriot avant sa retraite ?", ["Banquier", "Vermicellier (fabricant de pâtes)", "Notaire", "Médecin"], 1, "Goriot a fait fortune dans le commerce des pâtes et des grains."),
            qcm("Qui est Vautrin en réalité ?", ["Un policier infiltré", "Un forçat évadé surnommé Trompe-la-Mort", "Le frère de Victorine", "Un ancien amant de Mme Vauquer"], 1, "Vautrin est Jacques Collin, forçat évadé, arrêté grâce à la dénonciation de Mlle Michonneau."),
            qcm("Qui assiste à la mort de Goriot ?", ["Ses deux filles", "Rastignac et Bianchon", "Mme Vauquer et Poiret", "Vautrin"], 1, "Les filles de Goriot ne viennent pas : seuls Rastignac et Bianchon l'assistent et paient son enterrement."),
            qcm("Que signifie le « À nous deux maintenant ! » final ?", ["Rastignac rentre chez ses parents", "Rastignac lance un défi à la société parisienne qu'il veut conquérir", "Rastignac déclare son amour à Delphine", "Rastignac défie Vautrin en duel"], 1, "Après l'enterrement, Rastignac décide de conquérir Paris selon ses propres règles."),
        ]),
        exo(lid, 2, "Personnages et rôles", "Associez chaque personnage à sa description.", "association", [
            asso("Associez chaque personnage à son portrait.", [
                ("Goriot", "Le « Christ de la paternité »"),
                ("Rastignac", "Jeune ambitieux venu d'Angoulême"),
                ("Vautrin", "Tentateur cynique et forçat évadé"),
                ("Mme de Beauséant", "Cousine qui initie Rastignac au monde"),
                ("Delphine de Nucingen", "Fille de Goriot et épouse d'un banquier"),
            ]),
        ]),
        exo(lid, 3, "Vrai ou faux", "Indiquez si chaque affirmation est vraie ou fausse.", "vrai_faux", [
            vf("Le roman s'ouvre sur une longue description de la pension Vauquer.", True, "C'est une caractéristique du roman balzacien : le milieu est décrit avant l'action."),
            vf("Rastignac accepte le pacte de Vautrin et épouse Victorine.", False, "Rastignac hésite et refuse finalement de profiter du crime ; il n'épouse pas Victorine."),
            vf("Les personnages de Balzac peuvent réapparaître dans d'autres romans.", True, "C'est le principe du retour des personnages dans La Comédie humaine."),
            vf("Le roman se déroule au Moyen Âge.", False, "L'action se situe à Paris en 1819 – 1820, sous la Restauration."),
        ]),
        exo(lid, 4, "Compléter", "Complétez avec le mot qui convient.", "trous", [
            trou("Balzac regroupe ses romans dans un vaste ensemble intitulé La ____ humaine.", "Comédie", ["comédie", "Comedie", "comedie"], "La Comédie humaine regroupe près d'une centaine d'œuvres."),
            trou("La pension de famille où vivent les personnages s'appelle la pension ____.", "Vauquer", ["vauquer"], "La pension Vauquer est tenue par la veuve Vauquer."),
            trou("Rastignac lance son défi depuis le cimetière du Père-____.", "Lachaise", ["lachaise", "La Chaise", "la chaise"], "Goriot est enterré au cimetière du Père-Lachaise."),
        ]),
    ],
))

# ─────────────────────── IL ÉTAIT UNE FOIS UN VIEUX COUPLE HEUREUX ───────────────────────
lid = "guide-vieux-couple"
LECONS.append(lecon(
    lid, "lecture", "Guide Littéraire III — Il était une fois un vieux couple heureux (Mohammed Khaïr-Eddine)", "litterature",
    ["vieux_couple", "khair_eddine", "roman_maghrebin", "oeuvre_integrale"],
    [
        P("*Il était une fois un vieux couple heureux* est le dernier roman de **Mohammed Khaïr-Eddine**, publié en 2002, après la mort de l'auteur. Dans un village du **Sud marocain**, au cœur de l'Anti-Atlas, le récit suit la vie paisible d'un vieil homme et de sa femme. À travers leur quotidien, l'auteur rend hommage à la culture **amazighe**, à la sagesse des anciens et à un mode de vie menacé par la modernité et l'exode."),
        ST("Fiche de lecture"),
        T(["Rubrique", "Contenu"], [
            ["Titre", "Il était une fois un vieux couple heureux"],
            ["Auteur", "Mohammed Khaïr-Eddine (1941 – 1995)"],
            ["Date de parution", "2002 (Éditions du Seuil), publication posthume"],
            ["Genre", "Roman (récit au ton de conte, d'où la formule « Il était une fois »)"],
            ["Courant", "Littérature marocaine / maghrébine d'expression française"],
            ["Cadre spatial", "Un village de montagne dans le Sous (Sud du Maroc)"],
            ["Personnages principaux", "Le vieux Bouchaïb, ancien commerçant et lettré, et sa femme, appelée « la vieille »"],
        ]),
        ST("Biographie — Mohammed Khaïr-Eddine"),
        P("Né en 1941 à **Tafraout**, dans le Sous, Mohammed Khaïr-Eddine est l'une des voix les plus fortes de la littérature marocaine d'expression française. Cofondateur du mouvement poétique **Poésie Toute** et proche de la revue *Souffles*, il pratique une écriture violente et novatrice qu'il appelle la « **guérilla linguistique** ». Il vit longtemps en France (1965 – 1979) et publie notamment *Agadir* (1967), *Le Déterreur* (1973) et *Légende et vie d'Agoun'chich* (1984). Il meurt à Rabat en 1995. Son dernier roman, plus apaisé, revient aux sources de son enfance berbère."),
        ST("Un titre qui annonce un conte"),
        P("La formule « **Il était une fois** » est celle qui ouvre les contes. Elle place le récit dans un temps légendaire et donne au couple une dimension presque universelle. Le titre annonce aussi un paradoxe : un couple **vieux** mais **heureux**, dans une société qui change et oublie ses traditions."),
        ST("Ce que raconte le roman"),
        P("Le récit présente la vie quotidienne du vieux couple dans leur maison de montagne : les travaux, les repas, les visites, les conversations, les fêtes et les rites du village. Le vieux, qui a voyagé et fait du commerce dans sa jeunesse, est devenu un homme sage et lettré ; il consacre une partie de son temps à l'**écriture d'un long poème** sur l'histoire et les légendes de sa région. Sa femme, attentive et pleine de bon sens, partage sa vie avec tendresse et humour."),
        P("Autour d'eux, le village se transforme : beaucoup de jeunes partent vers les villes ou l'étranger, l'argent et les objets modernes arrivent, les anciennes solidarités s'affaiblissent. Le vieux observe ces changements avec lucidité. Le roman alterne descriptions de la nature, souvenirs, dialogues, réflexions sur le temps qui passe et sur la mort, sur un ton à la fois poétique, tendre et parfois ironique."),
        R("**Conseil :** ce guide présente l'œuvre dans ses grandes lignes. Pour l'examen, relisez le roman et notez vous-même, chapitre par chapitre, les événements, les lieux et les personnages secondaires : les questions portent toujours sur un extrait précis."),
        ST("Les personnages"),
        T(["Personnage", "Portrait et rôle"], [
            ["Le vieux (Bouchaïb)", "Ancien commerçant revenu au village, sage, pieux, cultivé et attaché à sa terre. Il écrit un poème pour transmettre la mémoire de sa région. Il incarne la sagesse et la fidélité aux racines."],
            ["La vieille", "Son épouse, présente à chaque page, travailleuse, généreuse et pleine de répartie. Leur entente est le cœur du « bonheur » annoncé par le titre."],
            ["Les villageois", "Voisins, parents, visiteurs : ils représentent la communauté, ses solidarités, mais aussi ses jalousies et ses transformations."],
        ]),
        ST("Les thèmes majeurs"),
        T(["Thème", "Explication"], [
            ["Le bonheur simple", "Un bonheur fait de complicité, de travail et d'harmonie avec la nature, loin de l'agitation des villes."],
            ["La vieillesse et la mort", "Le couple vit la vieillesse avec sérénité ; la mort est présente comme un aboutissement naturel."],
            ["Tradition et modernité", "Le roman montre la disparition progressive d'un mode de vie ancestral face à l'exode, à l'argent et aux objets modernes."],
            ["L'identité amazighe", "Langue, coutumes, fêtes, cuisine, architecture, paysages du Sous : l'œuvre est un hommage à la culture berbère."],
            ["La mémoire et l'écriture", "Le poème du vieux symbolise le besoin de transmettre l'histoire et les valeurs aux générations futures."],
            ["La nature", "La montagne, les saisons, les arbres (amandiers, arganiers) et les animaux occupent une grande place et rythment la vie."],
        ]),
        ST("L'écriture"),
        T(["Caractéristique", "Effet"], [
            ["Ton de conte et d'oralité", "Le récit rappelle les histoires racontées par les anciens"],
            ["Descriptions poétiques de la nature", "La montagne devient un personnage à part entière"],
            ["Dialogues vivants et humour", "La complicité du couple apparaît dans leurs échanges"],
            ["Mots amazighs et arabes", "Ils ancrent le récit dans la culture locale"],
            ["Écriture apaisée", "Contraste avec la violence des premières œuvres de l'auteur"],
        ]),
        PI("**Piège fréquent :** ne confondez pas ce roman avec une simple nostalgie du passé. Le vieux n'est pas aveugle : il voit les défauts de la tradition et comprend les changements. Le roman pose surtout la question de **ce qu'il faut transmettre**."),
    ],
    [
        exo(lid, 1, "Questions de compréhension", "Choisissez la bonne réponse.", "qcm", [
            qcm("Qui est l'auteur d'*Il était une fois un vieux couple heureux* ?", ["Ahmed Sefrioui", "Mohammed Khaïr-Eddine", "Driss Chraïbi", "Tahar Ben Jelloun"], 1, "Mohammed Khaïr-Eddine (1941 – 1995), né à Tafraout dans le Sous."),
            qcm("Où se déroule le roman ?", ["À Casablanca", "Dans un village de montagne du Sud marocain", "À Paris", "À Fès"], 1, "L'action se situe dans un village du Sous, dans l'Anti-Atlas."),
            qcm("Que rappelle la formule « Il était une fois » ?", ["Le début d'un article de presse", "Le début d'un conte", "Le début d'une lettre", "Le début d'une pièce de théâtre"], 1, "Elle place le récit dans un temps légendaire, comme un conte."),
            qcm("Quelle activité occupe le vieux dans sa retraite ?", ["Il écrit un long poème sur l'histoire de sa région", "Il dirige une école en ville", "Il voyage en Europe", "Il tient un hôtel"], 0, "Il écrit pour transmettre la mémoire et les légendes de sa région."),
            qcm("Quand le roman a-t-il été publié ?", ["En 1954", "En 1967", "En 2002, après la mort de l'auteur", "En 1835"], 2, "Khaïr-Eddine est mort en 1995 ; le roman est paru en 2002."),
        ]),
        exo(lid, 2, "Thèmes de l'œuvre", "Associez chaque thème à son illustration.", "association", [
            asso("Associez chaque thème à sa signification dans le roman.", [
                ("Tradition et modernité", "L'exode des jeunes et l'arrivée de l'argent transforment le village"),
                ("L'identité amazighe", "Langue, fêtes et coutumes du Sous"),
                ("La mémoire", "Le poème écrit par le vieux"),
                ("Le bonheur simple", "La complicité du couple et l'harmonie avec la nature"),
            ]),
        ]),
        exo(lid, 3, "Vrai ou faux", "Indiquez si chaque affirmation est vraie ou fausse.", "vrai_faux", [
            vf("Khaïr-Eddine a nommé son écriture violente et novatrice la « guérilla linguistique ».", True, "C'est l'expression qu'il emploie pour définir son style dans ses premières œuvres."),
            vf("Le dernier roman de Khaïr-Eddine est plus apaisé que ses premières œuvres.", True, "Il revient avec sérénité aux sources de son enfance berbère."),
            vf("Le roman fait l'éloge de la vie en grande ville.", False, "Il valorise au contraire la vie simple du village et s'inquiète de l'exode."),
        ]),
    ],
    a_valider=True,
))

# ─────────────────────────────── LEÇONS ───────────────────────────────
lid = "2bac-l01"
LECONS.append(lecon(
    lid, "style", "Leçon 1 — Le conte philosophique et l'ironie", "style",
    ["conte_philosophique", "ironie", "satire", "lumieres"],
    [
        P("Le **conte philosophique** est un genre inventé au XVIIIᵉ siècle par les philosophes des **Lumières**. Sous l'apparence d'une histoire plaisante et invraisemblable, il transmet une réflexion critique sur la société, la religion, la politique ou la philosophie. Son arme principale est l'**ironie**."),
        ST("Les caractéristiques du conte philosophique"),
        T(["Caractéristique", "Explication", "Dans Candide"], [
            ["Récit court et rapide", "Les événements s'enchaînent sans longues descriptions", "30 chapitres brefs, voyages en quelques lignes"],
            ["Merveilleux et invraisemblance", "Résurrections, coïncidences, pays imaginaires", "Pangloss pendu puis retrouvé vivant, l'Eldorado"],
            ["Personnages types", "Peu de psychologie, ils représentent des idées", "Pangloss = l'optimisme, Martin = le pessimisme"],
            ["Héros naïf", "Son regard neuf révèle l'absurdité du monde", "Candide, « l'esprit le plus simple »"],
            ["Visée argumentative", "Le récit démontre une thèse", "Critique de l'optimisme et des maux du siècle"],
            ["Morale finale", "Une leçon à retenir", "« Il faut cultiver notre jardin »"],
        ]),
        ST("L'ironie : définition"),
        P("L'**ironie** consiste à dire le contraire de ce que l'on pense ou à feindre d'approuver ce que l'on condamne, en laissant au lecteur le soin de comprendre la vraie pensée de l'auteur. Elle crée une **complicité** avec le lecteur et rend la critique plus efficace, parce qu'elle fait sourire."),
        T(["Procédé ironique", "Définition", "Exemple"], [
            ["Antiphrase", "Exprimer une idée par son contraire", "« Rien n'était si beau… que les deux armées. »"],
            ["Oxymore", "Unir deux mots contradictoires", "« boucherie héroïque »"],
            ["Hyperbole", "Exagérer pour ridiculiser", "Les « soixante et douze quartiers » de noblesse du baron"],
            ["Euphémisme", "Atténuer une horreur pour la rendre plus choquante", "Les soldats qui « ôtèrent du meilleur des mondes » des milliers d'hommes"],
            ["Fausse naïveté", "Feindre de ne pas comprendre", "Le regard de Candide sur l'autodafé"],
            ["Logique absurde", "Raisonnement faux présenté comme rigoureux", "« les jambes sont visiblement instituées pour être chaussées »"],
        ]),
        ST("La satire"),
        P("La **satire** est la critique moqueuse d'une institution, d'un groupe ou d'une idée. Dans *Candide*, la satire vise la guerre, l'Inquisition, les jésuites, la noblesse, les philosophes, les mœurs parisiennes et l'esclavage."),
        EX("*« Tout cela était si beau qu'on prit la résolution de recommencer. »* (formule ironique typique)\n→ L'adjectif « beau » appliqué à une horreur est une **antiphrase** : le lecteur comprend que l'auteur condamne ce qu'il semble admirer."),
        R("**Méthode pour repérer l'ironie :** cherchez un **décalage** entre le ton (éloge, admiration) et la réalité décrite (horreur, injustice). L'ironie est toujours un jugement implicite de l'auteur."),
    ],
    [
        exo(lid, 1, "Reconnaître les procédés", "Choisissez le procédé correspondant.", "qcm", [
            qcm("« boucherie héroïque » est :", ["Une comparaison", "Un oxymore", "Une métaphore filée", "Une anaphore"], 1, "Deux termes contradictoires sont associés : l'horreur (boucherie) et la gloire (héroïque)."),
            qcm("Dire « Quel beau travail ! » devant un désastre est :", ["Une antiphrase", "Une litote", "Une gradation", "Une personnification"], 0, "On exprime le contraire de ce que l'on pense : c'est une antiphrase."),
            qcm("Le conte philosophique appartient surtout au :", ["XVIᵉ siècle", "XVIIᵉ siècle", "XVIIIᵉ siècle", "XXᵉ siècle"], 2, "Il est inventé par les philosophes des Lumières au XVIIIᵉ siècle."),
            qcm("Quel est le rôle du héros naïf dans le conte philosophique ?", ["Rendre le récit réaliste", "Révéler l'absurdité du monde par son regard étonné", "Défendre les puissants", "Créer du suspense amoureux"], 1, "Sa naïveté met en lumière, par contraste, les injustices et les absurdités."),
        ]),
        exo(lid, 2, "Vrai ou faux", "Indiquez si chaque affirmation est vraie ou fausse.", "vrai_faux", [
            vf("Dans un conte philosophique, les personnages ont une psychologie très approfondie.", False, "Ce sont des types qui incarnent des idées."),
            vf("L'ironie crée une complicité entre l'auteur et le lecteur.", True, "Le lecteur doit comprendre le vrai sens au-delà des mots."),
            vf("La satire est une critique moqueuse.", True, "Elle ridiculise pour dénoncer."),
        ]),
    ],
))

lid = "2bac-l02"
LECONS.append(lecon(
    lid, "lecture", "Leçon 2 — Le roman réaliste : description, portrait et narrateur", "lecture_comprehension",
    ["roman_realiste", "description", "portrait", "balzac"],
    [
        P("Le **réalisme** est un mouvement littéraire du XIXᵉ siècle (Balzac, Stendhal, Flaubert, Maupassant) qui veut représenter **fidèlement la réalité** et la société de son temps, y compris dans ses aspects les plus banals ou les plus laids."),
        ST("Les caractéristiques du roman réaliste"),
        T(["Caractéristique", "Explication"], [
            ["Ancrage historique et géographique", "Dates, lieux réels, événements politiques précis (Paris, 1819)"],
            ["Personnages ordinaires", "Bourgeois, étudiants, commerçants, domestiques… issus de tous les milieux"],
            ["Descriptions détaillées", "Lieux, objets, vêtements, physionomies décrits avec précision"],
            ["Rôle de l'argent et du milieu social", "Le milieu explique le comportement des personnages"],
            ["Narrateur souvent omniscient", "Il connaît tout des personnages et commente leurs actions"],
        ]),
        ST("Les fonctions de la description"),
        T(["Fonction", "Rôle", "Exemple"], [
            ["Réaliste (référentielle)", "Donner l'illusion du réel", "La rue Neuve-Sainte-Geneviève, la salle à manger de la pension"],
            ["Explicative", "Le lieu révèle le personnage", "La pension misérable explique Mme Vauquer"],
            ["Symbolique", "Le décor annonce un destin ou un thème", "La pension, lieu de la déchéance de Goriot"],
            ["Narrative", "Préparer l'action, créer une attente", "Les pensionnaires présentés avant l'intrigue"],
        ]),
        ST("Le portrait"),
        P("Le **portrait** décrit un personnage. Il peut être **physique** (apparence, visage, vêtements) et **moral** (caractère, qualités, défauts). Chez Balzac, le physique traduit souvent le moral : c'est la **physiognomonie**."),
        T(["Élément", "Questions à se poser"], [
            ["Ordre de la description", "Du général au particulier ? De haut en bas ?"],
            ["Champs lexicaux", "Quels mots dominent : la saleté, la vieillesse, la richesse ?"],
            ["Figures de style", "Comparaisons, métaphores (Mme Vauquer comparée à un rat d'église)"],
            ["Point de vue", "Qui regarde : le narrateur, un personnage ?"],
            ["Effet produit", "Le portrait est-il valorisant, péjoratif, ironique ?"],
        ]),
        ST("Narrateur et focalisation"),
        T(["Focalisation", "Définition", "Indice"], [
            ["Zéro (omnisciente)", "Le narrateur sait tout : passé, pensées, avenir", "Commentaires généraux, connaissance de plusieurs personnages"],
            ["Interne", "On voit à travers les yeux d'un personnage", "Verbes de perception, pensées d'un seul personnage"],
            ["Externe", "On voit les faits de l'extérieur, sans accès aux pensées", "Le narrateur se comporte comme une caméra"],
        ]),
        R("Dans *Le Père Goriot*, la focalisation est surtout **zéro** (narrateur omniscient qui commente), mais certaines scènes sont vues **à travers le regard de Rastignac** (focalisation interne)."),
    ],
    [
        exo(lid, 1, "Questions de cours", "Choisissez la bonne réponse.", "qcm", [
            qcm("Quel auteur n'appartient PAS au réalisme ?", ["Balzac", "Flaubert", "Voltaire", "Maupassant"], 2, "Voltaire est un philosophe des Lumières (XVIIIᵉ siècle)."),
            qcm("Quand le narrateur connaît les pensées de tous les personnages, la focalisation est :", ["Interne", "Externe", "Zéro", "Multiple"], 2, "Le narrateur omniscient correspond à la focalisation zéro."),
            qcm("La description qui révèle le caractère d'un personnage à travers son lieu de vie a une fonction :", ["Explicative", "Comique", "Lyrique", "Épique"], 0, "Le lieu explique le personnage : fonction explicative."),
        ]),
        exo(lid, 2, "Associer", "Associez chaque élément à sa définition.", "association", [
            asso("Associez chaque notion à sa définition.", [
                ("Portrait moral", "Description du caractère"),
                ("Portrait physique", "Description de l'apparence"),
                ("Focalisation interne", "Vision à travers les yeux d'un personnage"),
                ("Focalisation externe", "Vision de l'extérieur, sans les pensées"),
            ]),
        ]),
    ],
))

lid = "2bac-l03"
LECONS.append(lecon(
    lid, "lecture", "Leçon 3 — La littérature maghrébine d'expression française", "litterature",
    ["litterature_maghrebine", "khair_eddine", "identite"],
    [
        P("La **littérature maghrébine d'expression française** regroupe les œuvres écrites en français par des auteurs marocains, algériens et tunisiens. Née surtout dans les années 1950, elle exprime la recherche d'identité, la critique sociale et le rapport complexe entre cultures."),
        ST("Les grandes étapes"),
        T(["Période", "Caractéristiques", "Auteurs et œuvres"], [
            ["Années 1950", "Littérature ethnographique : décrire la société traditionnelle", "Ahmed Sefrioui, *La Boîte à merveilles* (1954) ; Driss Chraïbi, *Le Passé simple* (1954)"],
            ["Années 1960 – 1970", "Révolte, critique sociale et politique, recherche formelle", "Mohammed Khaïr-Eddine, *Agadir* (1967) ; revue *Souffles* (1966)"],
            ["Années 1980 – 2000", "Mémoire, identité plurielle, retour aux sources", "Tahar Ben Jelloun, *La Nuit sacrée* (1987) ; Khaïr-Eddine, *Il était une fois un vieux couple heureux* (2002)"],
        ]),
        ST("Les thèmes récurrents"),
        T(["Thème", "Explication"], [
            ["L'identité", "Entre tradition et modernité, entre langue maternelle et langue française"],
            ["La famille et la société traditionnelle", "Le père, la mère, la médina, le village"],
            ["L'exil et l'émigration", "Le départ vers la ville ou l'Europe, le déracinement"],
            ["La mémoire", "Transmettre la culture des ancêtres avant qu'elle ne disparaisse"],
            ["La langue", "Le français transformé par l'arabe et l'amazigh"],
        ]),
        R("*Il était une fois un vieux couple heureux* se rattache à la dernière période : un **retour apaisé aux sources** amazighes, après une œuvre marquée par la révolte."),
    ],
    [
        exo(lid, 1, "Questions de cours", "Choisissez la bonne réponse.", "qcm", [
            qcm("*La Boîte à merveilles* a été écrite par :", ["Driss Chraïbi", "Ahmed Sefrioui", "Mohammed Khaïr-Eddine", "Kateb Yacine"], 1, "Ahmed Sefrioui, 1954."),
            qcm("La revue *Souffles* a été fondée en :", ["1954", "1966", "1987", "2002"], 1, "La revue Souffles, fondée en 1966, a renouvelé la littérature marocaine."),
            qcm("Quel thème est central dans la littérature maghrébine francophone ?", ["La chevalerie", "La quête d'identité", "La mythologie grecque", "La science-fiction"], 1, "La recherche d'identité entre cultures est un thème majeur."),
        ]),
    ],
))

lid = "2bac-l04"
LECONS.append(lecon(
    lid, "lecture", "Leçon 4 — Les outils d'analyse du récit", "lecture_comprehension",
    ["narrateur", "focalisation", "temps_du_recit", "rythme"],
    [
        P("Pour répondre aux questions de l'examen national, il faut maîtriser quelques **outils d'analyse du récit** : le statut du narrateur, la focalisation, les temps verbaux, le rythme et les types de discours."),
        ST("Le statut du narrateur"),
        T(["Narrateur", "Définition", "Exemple"], [
            ["Interne (personnage)", "Le narrateur est un personnage de l'histoire ; récit à la 1ʳᵉ personne", "*La Boîte à merveilles*"],
            ["Externe (absent)", "Le narrateur n'est pas un personnage ; récit à la 3ᵉ personne", "*Candide*, *Le Père Goriot*"],
        ]),
        ST("Les temps du récit"),
        T(["Temps", "Valeur dans le récit"], [
            ["Passé simple", "Actions de premier plan, ponctuelles, qui font avancer l'histoire"],
            ["Imparfait", "Arrière-plan : descriptions, habitudes, actions qui durent"],
            ["Présent de narration", "Rendre une scène plus vivante"],
            ["Présent de vérité générale", "Maximes, réflexions du narrateur (« L'argent, c'est la vie »)"],
            ["Plus-que-parfait", "Antériorité : retour en arrière"],
        ]),
        ST("Le rythme du récit"),
        T(["Procédé", "Effet", "Exemple"], [
            ["Scène", "Le temps du récit égale celui de l'histoire (dialogues)", "La discussion entre Vautrin et Rastignac"],
            ["Sommaire", "Résumer une longue période en peu de lignes", "Les voyages de Candide"],
            ["Ellipse", "Passer sous silence une période", "« Quelques mois plus tard… »"],
            ["Pause", "L'histoire s'arrête pour une description", "La description de la pension Vauquer"],
        ]),
        ST("Les types de discours rapporté"),
        T(["Discours", "Caractéristiques"], [
            ["Direct", "Paroles exactes, guillemets ou tirets, verbe de parole"],
            ["Indirect", "Paroles intégrées dans une subordonnée (« Il dit que… »), changement de pronoms et de temps"],
            ["Indirect libre", "Paroles ou pensées rapportées sans verbe introducteur ni guillemets, mais avec les marques du discours indirect"],
        ]),
        PI("**Piège :** l'auteur et le narrateur ne sont pas la même personne. Voltaire est l'auteur de *Candide*, mais c'est un narrateur anonyme qui raconte l'histoire."),
    ],
    [
        exo(lid, 1, "Questions de cours", "Choisissez la bonne réponse.", "qcm", [
            qcm("Le passé simple exprime surtout :", ["Les descriptions", "Les actions de premier plan", "Les vérités générales", "Les habitudes"], 1, "Il fait avancer l'histoire par des actions ponctuelles."),
            qcm("Une description longue qui arrête l'histoire est :", ["Une ellipse", "Une pause", "Un sommaire", "Une scène"], 1, "La pause descriptive suspend l'action."),
            qcm("Dans *Le Père Goriot*, le narrateur est :", ["Interne, à la 1ʳᵉ personne", "Externe et omniscient", "Rastignac lui-même", "Goriot"], 1, "Le récit est à la 3ᵉ personne, raconté par un narrateur omniscient."),
        ]),
        exo(lid, 2, "Associer", "Associez chaque temps à sa valeur.", "association", [
            asso("Associez chaque temps à sa valeur dans le récit.", [
                ("Passé simple", "Action de premier plan"),
                ("Imparfait", "Arrière-plan, description"),
                ("Plus-que-parfait", "Retour en arrière"),
                ("Présent de vérité générale", "Maxime du narrateur"),
            ]),
        ]),
    ],
))

lid = "2bac-l05"
LECONS.append(lecon(
    lid, "methode", "Leçon 5 — Méthodologie de l'examen national : l'étude de texte", "lecture_comprehension",
    ["methode", "examen_national", "comprehension", "regional_2bac"],
    [
        P("L'examen national de français de 2ème Bac dure en général **deux heures**. Il comporte une **étude de texte** à partir d'un extrait de l'une des œuvres au programme, puis une **production écrite**. Les questions de compréhension vérifient que vous connaissez l'œuvre et que vous savez analyser un passage."),
        ST("Les types de questions"),
        T(["Type de question", "Ce qu'on attend", "Conseil"], [
            ["Situer l'extrait", "Titre, auteur, genre, siècle, place du passage dans l'œuvre", "Rappelez brièvement ce qui précède et ce qui suit"],
            ["Identifier", "Narrateur, focalisation, type de texte, temps dominant, registre", "Toujours justifier par un indice précis du texte"],
            ["Relever", "Citer des mots ou expressions du texte", "Recopier exactement, entre guillemets"],
            ["Expliquer / interpréter", "Donner le sens d'une phrase, d'une figure de style", "Nommer le procédé, puis expliquer son effet"],
            ["Vrai / faux, QCM, tableau", "Vérifier la compréhension", "Justifier quand c'est demandé"],
            ["Question de réflexion personnelle", "Donner un avis argumenté", "Annoncer sa position, 2 arguments, 1 exemple"],
        ]),
        ST("Méthode pour « situer le passage »"),
        EX("*Ce passage est extrait du* **Père Goriot**, *roman réaliste d'Honoré de Balzac publié en 1835. Il se situe au début de l'œuvre, dans la première partie intitulée « Une pension bourgeoise », lorsque le narrateur décrit la pension Vauquer avant de présenter ses pensionnaires.*"),
        ST("La règle d'or : affirmer, justifier, expliquer"),
        T(["Étape", "Exemple"], [
            ["1. J'affirme", "Le narrateur est omniscient."],
            ["2. Je justifie (indice)", "Il connaît les pensées de Rastignac et le passé de Goriot : « … »"],
            ["3. J'explique (effet)", "Cela permet au lecteur de comprendre les motivations des personnages."],
        ]),
        R("**Gérer son temps :** environ **50 minutes** pour l'étude de texte et **1 heure** pour la production écrite, en gardant 10 minutes pour la relecture (accords, conjugaison, ponctuation)."),
        PI("**Erreurs à éviter :** répondre sans citer le texte ; confondre auteur et narrateur ; résumer au lieu d'analyser ; nommer une figure de style sans expliquer son effet."),
    ],
    [
        exo(lid, 1, "Méthode", "Choisissez la bonne réponse.", "qcm", [
            qcm("Pour « situer un passage », il faut indiquer :", ["Seulement le nom de l'auteur", "Le titre, l'auteur, le genre et la place du passage dans l'œuvre", "Son avis personnel", "Un résumé complet de l'œuvre"], 1, "Situer, c'est identifier l'œuvre et replacer l'extrait dans l'histoire."),
            qcm("Quand on relève un mot du texte, on doit :", ["Le reformuler", "Le recopier exactement entre guillemets", "Le traduire", "L'expliquer seulement"], 1, "Un relevé est une citation exacte."),
            qcm("Une bonne réponse d'analyse comporte :", ["Une affirmation seule", "Une affirmation, un indice du texte et une explication", "Un résumé", "Une citation sans commentaire"], 1, "Affirmer, justifier, expliquer."),
        ]),
        exo(lid, 2, "Vrai ou faux", "Indiquez si chaque affirmation est vraie ou fausse.", "vrai_faux", [
            vf("Il suffit de nommer une figure de style sans expliquer son effet.", False, "Il faut toujours expliquer l'effet produit."),
            vf("L'auteur et le narrateur peuvent être différents.", True, "L'auteur écrit ; le narrateur raconte."),
            vf("Il est conseillé de garder du temps pour relire sa copie.", True, "La relecture permet de corriger les fautes de langue."),
        ]),
    ],
))

lid = "2bac-l06"
LECONS.append(lecon(
    lid, "methode", "Leçon 6 — La production écrite à l'examen national", "production_ecrite",
    ["production_ecrite", "argumentation", "examen_national", "regional_2bac"],
    [
        P("La production écrite de l'examen national est le plus souvent un **texte argumentatif** en lien avec un thème des œuvres : l'argent, la guerre, la tolérance, le travail, la famille, la vieillesse, la tradition et la modernité, l'ambition…"),
        ST("Analyser le sujet"),
        T(["Étape", "Question à se poser"], [
            ["Thème", "De quoi parle le sujet ? (ex. : l'argent et les relations humaines)"],
            ["Problématique", "Quelle question pose-t-il ? (ex. : l'argent détruit-il les sentiments ?)"],
            ["Consigne", "Faut-il donner son avis, discuter deux thèses, réfuter une idée ?"],
            ["Type de plan", "Analytique, dialectique (oui / mais / donc) ou thématique"],
        ]),
        ST("La structure du texte"),
        T(["Partie", "Contenu"], [
            ["Introduction", "Amorce (idée générale), présentation du sujet, problématique, annonce du plan"],
            ["Développement", "2 ou 3 paragraphes : chacun = un argument + une explication + un exemple (tiré des œuvres si possible)"],
            ["Conclusion", "Bilan de la réflexion, réponse claire à la problématique, ouverture"],
        ]),
        ST("Des exemples tirés des œuvres"),
        T(["Thème", "Exemple utilisable"], [
            ["L'argent", "Les filles de Goriot ruinent leur père ; Rastignac veut réussir à tout prix"],
            ["La guerre et l'intolérance", "La « boucherie héroïque » et l'autodafé dans *Candide*"],
            ["Le travail", "« Le travail éloigne de nous trois grands maux » (Candide, ch. 30)"],
            ["L'esclavage et l'injustice", "Le nègre de Surinam dans *Candide*"],
            ["La vieillesse et la tradition", "Le vieux couple du Sous, attaché à sa terre et à ses valeurs"],
            ["L'amour paternel", "Le sacrifice du père Goriot"],
        ]),
        ST("Les connecteurs logiques utiles"),
        T(["Relation", "Connecteurs"], [
            ["Addition", "de plus, en outre, par ailleurs, également"],
            ["Opposition", "cependant, pourtant, néanmoins, en revanche, au contraire"],
            ["Cause", "car, en effet, puisque, étant donné que"],
            ["Conséquence", "donc, ainsi, c'est pourquoi, par conséquent"],
            ["Illustration", "par exemple, ainsi, comme le montre…"],
            ["Conclusion", "en définitive, en somme, pour conclure"],
        ]),
        R("**Barème indicatif :** respect de la consigne, cohérence du plan, qualité des arguments et des exemples, correction de la langue (orthographe, syntaxe, ponctuation) et présentation."),
    ],
    [
        exo(lid, 1, "Questions de méthode", "Choisissez la bonne réponse.", "qcm", [
            qcm("Un plan « oui / mais / donc » est un plan :", ["Analytique", "Dialectique", "Chronologique", "Descriptif"], 1, "Le plan dialectique confronte deux thèses avant une synthèse."),
            qcm("Chaque paragraphe du développement contient :", ["Un argument, une explication et un exemple", "Seulement une citation", "Le résumé de l'œuvre", "Une question rhétorique"], 0, "C'est la structure d'un paragraphe argumentatif efficace."),
            qcm("Quel connecteur exprime l'opposition ?", ["Donc", "En effet", "Cependant", "De plus"], 2, "« Cependant » introduit une idée opposée."),
        ]),
        exo(lid, 2, "Associer", "Associez chaque connecteur à la relation logique qu'il exprime.", "association", [
            asso("Associez chaque connecteur à sa valeur.", [
                ("Par conséquent", "Conséquence"),
                ("En revanche", "Opposition"),
                ("Puisque", "Cause"),
                ("En outre", "Addition"),
            ]),
        ]),
    ],
))

lid = "2bac-l07"
LECONS.append(lecon(
    lid, "methode", "Leçon 7 — Sujets types et fiche de révision des trois œuvres", "production_ecrite",
    ["sujets", "revision", "examen_national", "regional_2bac"],
    [
        P("Cette fiche rassemble l'essentiel à connaître sur les trois œuvres et propose des sujets de production écrite proches de ceux de l'examen national."),
        ST("Tableau comparatif des trois œuvres"),
        T(["", "Candide", "Le Père Goriot", "Il était une fois un vieux couple heureux"], [
            ["Auteur", "Voltaire", "Balzac", "Mohammed Khaïr-Eddine"],
            ["Date", "1759", "1835", "2002"],
            ["Siècle / mouvement", "XVIIIᵉ — Lumières", "XIXᵉ — Réalisme", "XXᵉ – XXIᵉ — Littérature maghrébine"],
            ["Genre", "Conte philosophique", "Roman réaliste", "Roman au ton de conte"],
            ["Narrateur", "Externe, omniscient, ironique", "Externe, omniscient", "Externe"],
            ["Thèmes", "Optimisme, guerre, fanatisme, esclavage, travail", "Paternité, argent, ambition, société parisienne", "Vieillesse, bonheur simple, tradition et modernité, identité amazighe"],
            ["Phrase clé", "« Il faut cultiver notre jardin. »", "« À nous deux maintenant ! »", "« Il était une fois… » (ton du conte)"],
        ]),
        ST("Sujets de production écrite"),
        P("**Sujet 1** — Voltaire affirme que « le travail éloigne de nous trois grands maux, l'ennui, le vice et le besoin ». Partagez-vous cette opinion ? Justifiez votre réponse par des arguments et des exemples."),
        P("**Sujet 2** — Dans *Le Père Goriot*, l'argent semble plus fort que les liens familiaux. L'argent rend-il les relations humaines moins sincères ? Développez votre point de vue."),
        P("**Sujet 3** — Faut-il préserver les traditions de nos ancêtres ou s'ouvrir complètement à la modernité ? Discutez cette question en vous appuyant sur votre lecture d'*Il était une fois un vieux couple heureux*."),
        P("**Sujet 4** — L'ironie est-elle une arme efficace pour dénoncer les injustices ? Répondez en vous appuyant sur *Candide* et sur vos lectures."),
        P("**Sujet 5** — Les personnes âgées ont-elles encore un rôle à jouer dans la société d'aujourd'hui ? Donnez votre avis de manière argumentée."),
        P("**Sujet 6** — L'ambition est-elle une qualité ou un défaut ? Appuyez-vous sur l'exemple de Rastignac."),
        R("Apprenez **trois citations par œuvre** et **un exemple précis par thème** : vous pourrez les réutiliser dans la plupart des sujets."),
    ],
    [
        exo(lid, 1, "Révision générale", "Choisissez la bonne réponse.", "qcm", [
            qcm("Quelle œuvre appartient au siècle des Lumières ?", ["Le Père Goriot", "Candide", "Il était une fois un vieux couple heureux", "La Boîte à merveilles"], 1, "Candide (1759) est une œuvre des Lumières."),
            qcm("« À nous deux maintenant ! » est prononcé par :", ["Candide", "Pangloss", "Rastignac", "Goriot"], 2, "C'est la dernière réplique de Rastignac."),
            qcm("Quelle œuvre se déroule dans le Sud marocain ?", ["Candide", "Le Père Goriot", "Il était une fois un vieux couple heureux", "Aucune"], 2, "Le roman de Khaïr-Eddine se déroule dans un village du Sous."),
        ]),
        exo(lid, 2, "Associer œuvres et auteurs", "Associez chaque œuvre à son auteur et à son genre.", "association", [
            asso("Associez chaque œuvre à son genre.", [
                ("Candide", "Conte philosophique"),
                ("Le Père Goriot", "Roman réaliste"),
                ("Il était une fois un vieux couple heureux", "Roman maghrébin au ton de conte"),
            ]),
        ]),
    ],
))

NIVEAU = {
    "code": "2bac",
    "nom": "2ème Année Baccalauréat",
    "description": "Préparation à l'Examen National de 2ème Bac (Chakib Badri) : guides complets des œuvres au programme (Candide de Voltaire, Le Père Goriot de Balzac, Il était une fois un vieux couple heureux de Mohammed Khaïr-Eddine), conte philosophique et ironie, roman réaliste, littérature maghrébine, outils d'analyse du récit, méthodologie de l'étude de texte et de la production écrite, sujets types.",
    "lecons": LECONS,
}

if __name__ == "__main__":
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out = os.path.join(root, "assets", "data", "2bac.json")
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        json.dump(NIVEAU, f, ensure_ascii=False, indent=2)
    print(f"{len(LECONS)} leçons, {sum(len(l['exercices']) for l in LECONS)} exercices -> {out}")
