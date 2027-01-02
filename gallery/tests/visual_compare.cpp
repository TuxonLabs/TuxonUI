// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Compares Gallery screenshots with the controlled references. Pixels in the
// masked rectangles (elements that depend on the environment: versions, the
// Qt platform, the colour scheme source, the font diagnostics) are ignored.
// A pixel differs when a channel differs by more than TOLERANCE; an image
// fails when more than MAX_RATIO of its unmasked pixels differ or when its
// size differs. A diff image (differing pixels opaque, the rest faded) is
// written for each failing image.
// Strict regions ("strict" in MASKS_JSON: images, rect, tolerance) guard
// small details that the image-wide limit would let through, such as the
// corners of a rounded border: one pixel differing there by more than the
// region's tolerance fails the image.
//   visual_compare REFERENCE_DIR ACTUAL_DIR MASKS_JSON DIFF_DIR [TOLERANCE] [MAX_RATIO]
#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QImage>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRect>
#include <QRegularExpression>
#include <cstdio>
#include <cstdlib>

namespace {

struct Mask
{
    QRegularExpression pattern;
    QRect rect;
    int tolerance = 0; // strict regions only
};

QList<Mask> readRegions(const QString &path, QStringView key)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {};
    QList<Mask> out;
    const QJsonArray masks = QJsonDocument::fromJson(file.readAll()).object().value(key).toArray();
    for (const QJsonValue &v : masks) {
        const QJsonObject m = v.toObject();
        const QJsonArray r = m.value(u"rect").toArray();
        out.append({QRegularExpression(QRegularExpression::anchoredPattern(m.value(u"images").toString())),
                    QRect(r.at(0).toInt(), r.at(1).toInt(), r.at(2).toInt(), r.at(3).toInt()),
                    m.value(u"tolerance").toInt(0)});
    }
    return out;
}

} // namespace

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    const QStringList args = app.arguments();
    if (args.size() < 5) {
        std::fprintf(stderr, "usage: visual_compare REFERENCE_DIR ACTUAL_DIR MASKS_JSON DIFF_DIR [TOLERANCE] [MAX_RATIO]\n");
        return 2;
    }
    const QDir references(args.at(1));
    const QDir actual(args.at(2));
    const QList<Mask> masks = readRegions(args.at(3), u"masks");
    const QList<Mask> strict = readRegions(args.at(3), u"strict");
    const QString diffDir = args.at(4);
    const int tolerance = args.size() > 5 ? args.at(5).toInt() : 16;
    const double maxRatio = args.size() > 6 ? args.at(6).toDouble() : 0.0005;
    if (masks.isEmpty()) {
        std::fprintf(stderr, "no masks read from %s\n", qPrintable(args.at(3)));
        return 2;
    }
    const QStringList names = references.entryList({QStringLiteral("*.png")}, QDir::Files, QDir::Name);
    if (names.isEmpty()) {
        std::fprintf(stderr, "no references in %s\n", qPrintable(references.path()));
        return 2;
    }
    QDir().mkpath(diffDir);
    int failed = 0;
    for (const QString &name : names) {
        const QImage ref = QImage(references.filePath(name)).convertToFormat(QImage::Format_ARGB32);
        const QImage img = QImage(actual.filePath(name)).convertToFormat(QImage::Format_ARGB32);
        if (img.isNull()) {
            std::printf("FAIL %s: no screenshot\n", qPrintable(name));
            ++failed;
            continue;
        }
        if (img.size() != ref.size()) {
            std::printf("FAIL %s: size %dx%d, reference %dx%d\n", qPrintable(name), img.width(), img.height(),
                        ref.width(), ref.height());
            ++failed;
            continue;
        }
        const QString base = name.chopped(4);
        QList<QRect> active;
        for (const Mask &m : masks)
            if (m.pattern.match(base).hasMatch())
                active.append(m.rect);
        QList<Mask> guarded;
        for (const Mask &m : strict)
            if (m.pattern.match(base).hasMatch())
                guarded.append(m);
        QImage diff(ref.size(), QImage::Format_ARGB32);
        qint64 compared = 0, differing = 0, strictDiffering = 0;
        for (int y = 0; y < ref.height(); ++y) {
            const QRgb *a = reinterpret_cast<const QRgb *>(ref.constScanLine(y));
            const QRgb *b = reinterpret_cast<const QRgb *>(img.constScanLine(y));
            QRgb *d = reinterpret_cast<QRgb *>(diff.scanLine(y));
            for (int x = 0; x < ref.width(); ++x) {
                bool masked = false;
                for (const QRect &r : active)
                    if (r.contains(x, y)) {
                        masked = true;
                        break;
                    }
                const int gray = qGray(b[x]);
                d[x] = qRgba(gray, gray, gray, 48);
                if (masked)
                    continue;
                ++compared;
                const int delta = std::max({std::abs(qRed(a[x]) - qRed(b[x])), std::abs(qGreen(a[x]) - qGreen(b[x])),
                                            std::abs(qBlue(a[x]) - qBlue(b[x])), std::abs(qAlpha(a[x]) - qAlpha(b[x]))});
                bool strictFail = false;
                for (const Mask &g : guarded)
                    if (g.rect.contains(x, y) && delta > g.tolerance) {
                        strictFail = true;
                        break;
                    }
                if (strictFail)
                    ++strictDiffering;
                if (delta > tolerance || strictFail) {
                    ++differing;
                    d[x] = b[x] | 0xff000000;
                }
            }
        }
        const double ratio = compared ? double(differing) / double(compared) : 0.0;
        const bool ok = ratio <= maxRatio && strictDiffering == 0;
        std::printf("%s %s: %lld of %lld pixels differ (%.4f%%, limit %.4f%%), %lld in strict regions, %lld masked\n",
                    ok ? "PASS" : "FAIL", qPrintable(name), differing, compared, ratio * 100.0, maxRatio * 100.0,
                    strictDiffering, qint64(ref.width()) * ref.height() - compared);
        if (!ok) {
            ++failed;
            diff.save(QDir(diffDir).filePath(base + QStringLiteral("-diff.png")));
        }
    }
    std::printf("%lld images, %d failed\n", qint64(names.size()), failed);
    return failed ? 1 : 0;
}
